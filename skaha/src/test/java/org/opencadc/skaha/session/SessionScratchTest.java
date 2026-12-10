package org.opencadc.skaha.session;

import static org.opencadc.skaha.KubernetesApi.NAMESPACE;

import io.fabric8.kubernetes.api.model.Container;
import io.fabric8.kubernetes.api.model.PodBuilder;
import io.fabric8.kubernetes.api.model.Quantity;
import io.fabric8.kubernetes.api.model.SecretBuilder;
import io.fabric8.kubernetes.api.model.Volume;
import io.fabric8.kubernetes.api.model.batch.v1.Job;
import java.util.List;
import org.junit.Assert;
import org.junit.Before;
import org.junit.Rule;
import org.junit.Test;
import org.junit.rules.RuleChain;
import org.opencadc.skaha.KubernetesApi;
import org.opencadc.skaha.session.SessionRequests.Request;
import org.opencadc.skaha.session.SessionRequests.Response;

/** Optional {@code scratch} on session create and desktop-app attach, applied to ephemeral-storage. */
public class SessionScratchTest {
    private final KubernetesApi api = new KubernetesApi();
    private final SessionRequests requests = new SessionRequests();

    @Rule
    public final RuleChain rules = RuleChain.outerRule(this.api).around(this.requests);

    @Before
    public void cluster() {
        this.api.clusterQueue("cq", "default");
        this.api
                .server()
                .expect()
                .patch()
                .withPath("/api/v1/namespaces/" + NAMESPACE
                        + "/secrets/registry-auth-alice?fieldManager=skaha&force=true")
                .andReturn(
                        200,
                        new SecretBuilder()
                                .withNewMetadata()
                                .withName("registry-auth-alice")
                                .endMetadata()
                                .build())
                .always();
    }

    @Test
    public void omittedNotebookKeepsTemplateEphemeralStorage() throws Exception {
        assertEphemeral(job(launch("notebook", "omitted")), "20Gi", "200Gi");
    }

    @Test
    public void omittedDesktopKeepsTemplateEphemeralStorage() throws Exception {
        assertEphemeral(job(launch("desktop", "omitted")), "2Gi", "10Gi");
    }

    @Test
    public void notebookScratchWritesRequestAndLimit() throws Exception {
        assertEphemeral(job(launch("notebook", "forty").param("scratch", "40Gi")), "40Gi", "40Gi");
    }

    @Test
    public void notebookScratchEqualToMinimumIsAccepted() throws Exception {
        assertEphemeral(job(launch("notebook", "min").param("scratch", "20Gi")), "20Gi", "20Gi");
    }

    @Test
    public void notebookScratchBareNumberIsBytesAndRejectedBelowMinimum() throws Exception {
        Assert.assertThrows(
                IllegalArgumentException.class,
                () -> this.requests.post(launch("notebook", "bytes").param("scratch", "20")));
        final Response response =
                this.requests.run("POST", launch("notebook", "bytes").param("scratch", "20"));
        Assert.assertEquals(response.text(), 400, response.code);
        Assert.assertTrue(
                this.api.client().batch().v1().jobs().list().getItems().isEmpty());
    }

    @Test
    public void notebookScratchBelowMinimumIsRejected() throws Exception {
        Assert.assertThrows(
                IllegalArgumentException.class,
                () -> this.requests.post(launch("notebook", "ten").param("scratch", "10Gi")));
        final Response response =
                this.requests.run("POST", launch("notebook", "ten").param("scratch", "10Gi"));
        Assert.assertEquals(response.text(), 400, response.code);
        Assert.assertTrue(
                this.api.client().batch().v1().jobs().list().getItems().isEmpty());
    }

    @Test
    public void notebookScratchEqualToLimitIsAccepted() throws Exception {
        assertEphemeral(job(launch("notebook", "max").param("scratch", "200Gi")), "200Gi", "200Gi");
    }

    @Test
    public void notebookScratchComparesBinaryUnits() throws Exception {
        assertEphemeral(job(launch("notebook", "mibi").param("scratch", "20480Mi")), "20480Mi", "20480Mi");
    }

    @Test
    public void invalidNotebookScratchCreatesNoJob() throws Exception {
        for (final String scratch : List.of("20GiB", "0", "201Gi", "nope")) {
            final IllegalArgumentException thrown = Assert.assertThrows(
                    scratch,
                    IllegalArgumentException.class,
                    () -> this.requests.post(launch("notebook", "bad").param("scratch", scratch)));
            Assert.assertTrue(thrown.getMessage(), thrown.getMessage().contains("scratch"));
            final Response response =
                    this.requests.run("POST", launch("notebook", "bad").param("scratch", scratch));
            Assert.assertEquals(response.text(), 400, response.code);
        }
        Assert.assertTrue(
                this.api.client().batch().v1().jobs().list().getItems().isEmpty());
    }

    @Test
    public void desktopScratchWritesRequestAndLimit() throws Exception {
        assertEphemeral(job(launch("desktop", "eight").param("scratch", "8Gi")), "8Gi", "8Gi");
    }

    @Test
    public void desktopScratchBelowTemplateRequestIsRejected() throws Exception {
        Assert.assertThrows(
                IllegalArgumentException.class,
                () -> this.requests.post(launch("desktop", "one").param("scratch", "1Gi")));
        final Response response =
                this.requests.run("POST", launch("desktop", "one").param("scratch", "1Gi"));
        Assert.assertEquals(response.text(), 400, response.code);
        Assert.assertTrue(
                this.api.client().batch().v1().jobs().list().getItems().isEmpty());
    }

    @Test
    public void desktopScratchAboveTemplateLimitIsRejected() throws Exception {
        Assert.assertThrows(
                IllegalArgumentException.class,
                () -> this.requests.post(launch("desktop", "eleven").param("scratch", "11Gi")));
        final Response response =
                this.requests.run("POST", launch("desktop", "eleven").param("scratch", "11Gi"));
        Assert.assertEquals(response.text(), 400, response.code);
        Assert.assertTrue(
                this.api.client().batch().v1().jobs().list().getItems().isEmpty());
    }

    @Test
    public void desktopAppAttachScratchWritesRequestAndLimit() throws Exception {
        final String sessionID =
                this.requests.post(launch("desktop", "parent")).text().trim();
        final Job desktop = job(sessionID);
        this.api
                .client()
                .pods()
                .resource(new PodBuilder()
                        .withNewMetadata()
                        .withName(desktop.getMetadata().getName() + "-x1y2z")
                        .withLabels(
                                desktop.getSpec().getTemplate().getMetadata().getLabels())
                        .endMetadata()
                        .withSpec(desktop.getSpec().getTemplate().getSpec())
                        .withNewStatus()
                        .withPodIP("10.0.0.5")
                        .endStatus()
                        .build())
                .create();
        final String appID = this.requests
                .post(new Request(sessionID + "/app")
                        .param("image", SessionRequests.REGISTRY + "/skaha/terminal:1.0")
                        .param("scratch", "30Gi")
                        .registryAuth("alice", "s3cret"))
                .text()
                .trim();
        final Job app = this.api
                .client()
                .batch()
                .v1()
                .jobs()
                .withLabel("canfar.net/app-id", appID)
                .list()
                .getItems()
                .get(0);
        assertEphemeral(app, "30Gi", "30Gi");
    }

    @Test
    public void batchScratchWritesRequestAndLimit() throws Exception {
        assertEphemeral(job(launch("batch", "batch").param("cmd", "true").param("scratch", "40Gi")), "40Gi", "40Gi");
    }

    @Test
    public void otherKindsAcceptScratch() throws Exception {
        for (final String kind : List.of("carta", "contributed", "firefly", "headless")) {
            final Request create = launch(kind, kind).param("scratch", "40Gi");
            if ("headless".equals(kind)) {
                create.param("cmd", "true");
            }
            assertEphemeral(job(create), "40Gi", "40Gi");
        }
    }

    @Test
    public void parseTreatsMissingAndBlankAsOmitted() {
        Assert.assertNull(Scratch.fromRequest(null));
        Assert.assertNull(Scratch.fromRequest(""));
        Assert.assertNull(Scratch.fromRequest("   "));
        Assert.assertEquals("40Gi", Scratch.fromRequest("  40Gi  ").quantity());
        Assert.assertEquals("1", Scratch.fromRequest("1").quantity());
        Assert.assertEquals("1.5Gi", Scratch.fromRequest("1.5Gi").quantity());
        Assert.assertEquals("1e3", Scratch.fromRequest("1e3").quantity());
        Assert.assertEquals("1000M", Scratch.fromRequest("1000M").quantity());
        Assert.assertEquals("1Ki", Scratch.fromRequest("1Ki").quantity());
        for (final String invalid : List.of("20GiB", "20GB", "20 Gi", "nope", "0", "-1Gi", "0Gi")) {
            final IllegalArgumentException thrown =
                    Assert.assertThrows(invalid, IllegalArgumentException.class, () -> Scratch.fromRequest(invalid));
            Assert.assertEquals("Invalid value for 'scratch': " + invalid, thrown.getMessage());
        }
    }

    private Job job(final Request create) throws Exception {
        return job(this.requests.post(create).text().trim());
    }

    private Job job(final String sessionID) {
        final List<Job> jobs = this.api
                .client()
                .batch()
                .v1()
                .jobs()
                .withLabel("canfar.net/id", sessionID)
                .withoutLabel("canfar.net/app-id")
                .list()
                .getItems();
        Assert.assertEquals(1, jobs.size());
        return jobs.get(0);
    }

    private static Request launch(final String kind, final String name) {
        return new Request(null)
                .param("type", kind)
                .param("image", SessionFixtures.image(kind))
                .param("name", name)
                .registryAuth("alice", "s3cret");
    }

    private static void assertEphemeral(final Job job, final String request, final String limit) {
        final Container container =
                job.getSpec().getTemplate().getSpec().getContainers().get(0);
        assertQuantity(request, container.getResources().getRequests().get("ephemeral-storage"));
        assertQuantity(limit, container.getResources().getLimits().get("ephemeral-storage"));
        for (final Volume volume : job.getSpec().getTemplate().getSpec().getVolumes()) {
            if (volume.getEmptyDir() != null && "scratch-dir".equals(volume.getName())) {
                Assert.assertNull(volume.getEmptyDir().getSizeLimit());
            }
        }
    }

    private static void assertQuantity(final String expected, final Quantity actual) {
        Assert.assertNotNull(expected, actual);
        Assert.assertEquals(
                expected, 0, new Quantity(expected).getNumericalAmount().compareTo(actual.getNumericalAmount()));
    }
}
