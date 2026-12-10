# Changelog

## [1.7.1](https://github.com/opencadc/science-platform/compare/1.7.0...1.7.1) (2026-12-10)


### Bug Fixes

* **helm:** default communities to an empty map ([28c4e02](https://github.com/opencadc/science-platform/commit/28c4e02fcedde40210db2c6826c43b537629d540))
* **metrics:** build the image on Python 3.14 ([edd927d](https://github.com/opencadc/science-platform/commit/edd927d21d81c96bc4922d347803cf0e7ca3abe7))
* **metrics:** build the image on Python 3.14 ([368d034](https://github.com/opencadc/science-platform/commit/368d034006fa6ad1019a57164cd10bb00fb26f17))

## [1.7.0](https://github.com/opencadc/science-platform/compare/1.6.3...1.7.0) (2026-11-25)


### Features

* add node affinity for metrics service ([9146ea4](https://github.com/opencadc/science-platform/commit/9146ea41f55a2ee877df8d8bf0bea9b7affebbc2))
* add node affinity for metrics service ([98ba62a](https://github.com/opencadc/science-platform/commit/98ba62aaa7ed4ec464c4cf98afb553204cad796f))


### Bug Fixes

* modified test and ensure empty object for node affinity ([8b244d5](https://github.com/opencadc/science-platform/commit/8b244d5afb9b118d91716b1ce966afd5873393d9))
* update readme with helm docs ([d28d04e](https://github.com/opencadc/science-platform/commit/d28d04ec58bbf4a9a2e3e493cb66da822859e15d))

## [1.6.3](https://github.com/opencadc/science-platform/compare/1.6.2...1.6.3) (2026-11-04)


### Bug Fixes

* cve fixes from jackson library ([5bb36e6](https://github.com/opencadc/science-platform/commit/5bb36e6ed6b08c3cbaffc55b12ee17961d91b340))

## [1.6.2](https://github.com/opencadc/science-platform/compare/1.6.1...1.6.2) (2026-11-03)


### Bug Fixes

* linter fixes ([2a8117d](https://github.com/opencadc/science-platform/commit/2a8117dfe12673189dc1bbb126e8148d10eb7ffa))
* update image to fix cert cve ([216bf3e](https://github.com/opencadc/science-platform/commit/216bf3e2cf592a21c1513998858ac33fe889074e))

## [1.6.1](https://github.com/opencadc/science-platform/compare/1.6.0...1.6.1) (2026-11-02)


### Miscellaneous Chores

* refresh base image ([892ba23](https://github.com/opencadc/science-platform/commit/892ba230f8f0b89d746ed7b6fbc3ddc0e8622d6f))

## [1.6.0](https://github.com/opencadc/science-platform/compare/1.6.0...1.6.0) (2026-10-20)


### ⚠ BREAKING CHANGES

* **helm:** chart values move from metricsBackend to metrics; a leftover metricsBackend key fails the render. metrics.redis.urlSecret is removed.

### Features

* add group cache to prevent gms calls and make fsgroup optional with warning ([5ea99e9](https://github.com/opencadc/science-platform/commit/5ea99e90091aac3eea6b298abbfb64938d8177f3))
* add permissions api support config with group access ([846bd18](https://github.com/opencadc/science-platform/commit/846bd18df7489617ab01bb65500c752f66b82cc1))
* allow for different session authorizers ([c031183](https://github.com/opencadc/science-platform/commit/c0311839261a60f1aa7d7da5ec3d0f0abc53909d))
* CANFAR Science Platform Grafana dashboards ([#1147](https://github.com/opencadc/science-platform/issues/1147)) ([faca289](https://github.com/opencadc/science-platform/commit/faca289eb5ae3da86f0342fcaef5a282e5078c49))
* first broken pass for replacing group authorization access ([e7e703d](https://github.com/opencadc/science-platform/commit/e7e703dea361e0cbd4f0b37cfefd99fcfcea1c4a))
* **helm:** add pre-upgrade job to migrate canfar-net session labels ([6c4186d](https://github.com/opencadc/science-platform/commit/6c4186de41d7d6a6a3ff05c51c866574e36198ab))
* **helm:** generate Metrics cache Secret once with uuidv4 ([68829eb](https://github.com/opencadc/science-platform/commit/68829ebdae5b833ffe962b367f9b860cf8b343f6))
* **helm:** rename metricsBackend to metrics and share Skaha Redis ([6f63694](https://github.com/opencadc/science-platform/commit/6f636948f440811ade3e02c75d3e3ea6e571a623))
* **helm:** require co-deployed metrics with skaha ([1f994f6](https://github.com/opencadc/science-platform/commit/1f994f64f10059bb9720c0b284a89722f02879fa))
* **helm:** require co-deployed Metrics with Skaha ([8120cf6](https://github.com/opencadc/science-platform/commit/8120cf6cb198a873000a429de1e39ee9bca16ae6))
* implement session auth with existing group or remote service ([beb4083](https://github.com/opencadc/science-platform/commit/beb4083c342571f2509de36e1a261fe07af283c4))
* **metrics:** add cached four-surface usage API ([#1181](https://github.com/opencadc/science-platform/issues/1181)) ([8fe82b2](https://github.com/opencadc/science-platform/commit/8fe82b2b8fa48f7a1932a6117e02ae08afa14362))
* **metrics:** add cached usage API and standalone validation ([e1071cb](https://github.com/opencadc/science-platform/commit/e1071cb42bc372e6667a447ddfa9337e97d2745c))
* **metrics:** add configuration for metrics package with changelog and release settings ([954afb2](https://github.com/opencadc/science-platform/commit/954afb25f3cb0aea9b7641187f310d470d2da476))
* **metrics:** add Helm chart, Minikube scripts, and CI updates ([4af37e3](https://github.com/opencadc/science-platform/commit/4af37e31bc98db5df73b809bea1e9dddd930de06))
* **metrics:** add metrics pre-commit hook for automated checks ([7564d2d](https://github.com/opencadc/science-platform/commit/7564d2d710b0ab2e67a805c115b4e8e45eee4b69))
* **metrics:** implement CI/CD workflows for Metrics API, including linting, testing, and release automation ([38432e0](https://github.com/opencadc/science-platform/commit/38432e020d2081e4e43f30ea80dcc856ac7e92b4))
* **metrics:** Kueue Helm RBAC, Minikube helpers, and CI ([5b18b8d](https://github.com/opencadc/science-platform/commit/5b18b8d4718fa2544f53e0789800b3a9011f4842))
* **metrics:** M1 compose stack, prerequisites, CI and docs ([de0226d](https://github.com/opencadc/science-platform/commit/de0226ddea97b48d972a06389c06c2d2c1d47ea9))
* **metrics:** minikube smoke, Skaffold, and platform metrics cleanup ([90bb692](https://github.com/opencadc/science-platform/commit/90bb6920ff4c60fced228b7453138382040cfdab))
* show session names in browser titles ([038672c](https://github.com/opencadc/science-platform/commit/038672ce66d66d56c2b1e22fcbcf262bb5bc8360))
* show session names in browser titles ([7ffd984](https://github.com/opencadc/science-platform/commit/7ffd984b6f5c36a86066437d77634b57eb195088))
* **skaha:** add dummy MetricsDAO with platform metrics fixture ([c69f3c8](https://github.com/opencadc/science-platform/commit/c69f3c82eb270a036b40deb8e024a8acfbe78a30))
* **skaha:** add HTTP MetricsDAO for platform metrics backend ([b33dd65](https://github.com/opencadc/science-platform/commit/b33dd6516e10dfd07f0c9d6eda9a69a5be0bcd3c))
* **skaha:** add HTTP MetricsDAO for platform metrics backend ([a2e4b40](https://github.com/opencadc/science-platform/commit/a2e4b4072fd4b849f072e9881579fb7a503cc9fc))
* **skaha:** add MetricsDAO seam and platform metrics model ([ac7b82a](https://github.com/opencadc/science-platform/commit/ac7b82a4b1ad4d16de3297ffe4fc8486a0bc01d0))
* **skaha:** add SessionLabelPlan projections for launch labels ([ed61af2](https://github.com/opencadc/science-platform/commit/ed61af200887c9e6909cfbd5fbe7c9ff36884290))
* **skaha:** consume usage metrics and align Helm deployment ([ac50bec](https://github.com/opencadc/science-platform/commit/ac50bec09b3fb6e2bfdc9ff5897895feb1b0b363))
* **skaha:** consume usage metrics and align Helm permissions ([e5f8352](https://github.com/opencadc/science-platform/commit/e5f835225819a3c9a4dc9c76601a2e02a4da65d5))
* **skaha:** expose GPU capacity in platform stats ([7a4d83a](https://github.com/opencadc/science-platform/commit/7a4d83aea9bc761f1b79d449b2fba8689db5adcc))
* **skaha:** map platform metrics to ResourceStats cluster fields ([2788ddb](https://github.com/opencadc/science-platform/commit/2788ddb8bf3e0a1be885a8361aa8d82b9c88c7e6))
* **skaha:** OTel Java Agent ([e1c24e3](https://github.com/opencadc/science-platform/commit/e1c24e37a40d811c3b4826c742fdefed804948ee))
* **skaha:** platform stats session ceiling from LimitRange ([98bc3d5](https://github.com/opencadc/science-platform/commit/98bc3d50bd4215751248487f9a35d34c3556bc66))
* **skaha:** platform stats session ceiling from resource context file ([0e9996a](https://github.com/opencadc/science-platform/commit/0e9996af195d5b46d615d4800d1d92061ca6b234))
* **skaha:** return 503 when platform metrics backend fails ([bbfbb7d](https://github.com/opencadc/science-platform/commit/bbfbb7da4bbec2400da2d0c6920872311cf4b743))
* **skaha:** wire otel java agent ([d059d81](https://github.com/opencadc/science-platform/commit/d059d8128384a6b16d9b064764c3da67fe951ec1))
* **skaha:** wire platform stats cluster totals to dummy MetricsDAO ([14d8a87](https://github.com/opencadc/science-platform/commit/14d8a87ee3310b11ecda23ce5d64720e079d11f1))


### Bug Fixes

* accept current user or certificate for auth to storage ([d2d69df](https://github.com/opencadc/science-platform/commit/d2d69df1d2c9204de80aa94b10cc318cad015a97))
* add annotations support to skaha and javadoc ([f775d4c](https://github.com/opencadc/science-platform/commit/f775d4c5eb8bd7ccbefa5f4b88baff40b9f71933))
* add papi config to reg properties ([099ca6b](https://github.com/opencadc/science-platform/commit/099ca6b187a91d2c82420fe2711982b34f0a8ce9))
* add patch job permission ([9b77dd9](https://github.com/opencadc/science-platform/commit/9b77dd9de8069cb5060e08ab45d9b83a9586d5c3))
* add the chart and storage papi updates ([62cdca8](https://github.com/opencadc/science-platform/commit/62cdca830efa72f560a42a82bfa57139caab774a))
* added group gid querying ([4bf7853](https://github.com/opencadc/science-platform/commit/4bf7853a9c941b27cd74e44ac7f23f08b44d909f))
* added probes ([dc4a06a](https://github.com/opencadc/science-platform/commit/dc4a06ae040b96e1b305c540cab0c8d3e2ed18df))
* adjust fetch depth for ratchet ([f3a9dc8](https://github.com/opencadc/science-platform/commit/f3a9dc8d1e0f5d4c9784abb6b0505a172186f438))
* bug fix to use integers to represent thread counts ([98214ff](https://github.com/opencadc/science-platform/commit/98214ff9af60bc259cb92feb31b8f742d4ab0579))
* bug fix to use integers to represent thread counts ([7fd83ad](https://github.com/opencadc/science-platform/commit/7fd83ada0d822ca29e05f239d5cc74d81fd87182))
* build edge on ghcr ([8a495b3](https://github.com/opencadc/science-platform/commit/8a495b38812d9776eae2312825b973d040926505))
* **build:** metrics ([2f7154b](https://github.com/opencadc/science-platform/commit/2f7154b46430d7d874281db8f5e4a6ad67611c30))
* **build:** system ([8ec83b0](https://github.com/opencadc/science-platform/commit/8ec83b02417a3d5f1e5329be957b0f187c3c3e22))
* chart version release ([39d6a2c](https://github.com/opencadc/science-platform/commit/39d6a2c007257b3b00cf8e2c52bd024e949b762f))
* **ci:** bound minikube smoke waits and image loads ([754b23c](https://github.com/opencadc/science-platform/commit/754b23ca824241ef76cc31372e620d6a0bad036d))
* **ci:** group Dependabot updates and unblock PR checks ([d6efd20](https://github.com/opencadc/science-platform/commit/d6efd20a9668a871024affae8fa6402ee51b9f1a))
* **ci:** group Dependabot updates and unblock PR checks ([7508c53](https://github.com/opencadc/science-platform/commit/7508c536ec14a7a6d6391b44a9a2d25198839a9d))
* **ci:** updated paths-filter action ([88e4b0b](https://github.com/opencadc/science-platform/commit/88e4b0baaa8b5a054b2168663ccdafa1ef709ba3))
* configure queue version ([d725e07](https://github.com/opencadc/science-platform/commit/d725e07b8a4cd6f7bc8c67d74a205412c7611692))
* create cluster role by default ([9524f99](https://github.com/opencadc/science-platform/commit/9524f99bc152f94706f5269f0452de3fef788ad0))
* **dashboards:** OOM attribution, drilldown rework, and a consistency pass ([#1169](https://github.com/opencadc/science-platform/issues/1169)) ([d0d8a46](https://github.com/opencadc/science-platform/commit/d0d8a46885655bad5702bca53cd225ff64e674df))
* **dashboards:** query the instruments the metrics service exports ([fe51411](https://github.com/opencadc/science-platform/commit/fe51411ef5c438eb90d874dc6170b2335cfdc9fc))
* docker fixes ([cb9dfcc](https://github.com/opencadc/science-platform/commit/cb9dfcc219555cf4a1b3f8240c27fac64a63d6cc))
* ensure auth security id is passed to cavern for transfer ([50d1d01](https://github.com/opencadc/science-platform/commit/50d1d01a1fd092fbc0fad6248f958f1c15e78b20))
* fix docker build ([f13ad09](https://github.com/opencadc/science-platform/commit/f13ad09a76c30b29117d5bd6afbcc75382bed312))
* fix for carta cookies ([3dedfbb](https://github.com/opencadc/science-platform/commit/3dedfbb487064e55afae576ff52423b9646d88e5))
* fix for carta cookies ([7d4f4e8](https://github.com/opencadc/science-platform/commit/7d4f4e8def85f8a1d47c1c3e0e3297570851ea7e))
* fix for how permissions api client is called and configured ([63bab4b](https://github.com/opencadc/science-platform/commit/63bab4bc0f4245bacc3834255d5527bd00bb7098))
* fix for how session denied access is conveyed ([953ae8d](https://github.com/opencadc/science-platform/commit/953ae8d997fc6ee9c3297e9ba09a91f55d9b1778))
* fix for how session denied access is conveyed ([100c6c0](https://github.com/opencadc/science-platform/commit/100c6c0aef57162a34911c1277b62e3983133c57))
* fix for int test ([bd0be3a](https://github.com/opencadc/science-platform/commit/bd0be3a7e8dcdb1bada04f0a9701639847ca19fc))
* fix for shm in launch ([c23c5c8](https://github.com/opencadc/science-platform/commit/c23c5c85abac5b9742b80212ca55d1d3bdc31e40))
* fix for shm in launch ([0754d2c](https://github.com/opencadc/science-platform/commit/0754d2cb217016db7e343add2c1975e92a36b7d6))
* fix for sym link applications ([a0e132f](https://github.com/opencadc/science-platform/commit/a0e132f551148e568755e4c04811f3a875130fa4))
* fix for sym link applications ([7df23bf](https://github.com/opencadc/science-platform/commit/7df23bf6a2d27957642f12cb127c087b4120a561))
* fix to add caching and fix call to cavern ([5e51114](https://github.com/opencadc/science-platform/commit/5e51114fa8ab6b04611b83c14c5152690146f604))
* fix to expire cache in Redis when needed ([0541f88](https://github.com/opencadc/science-platform/commit/0541f88a9cffb7fd4697b06373c767733a49e1b0))
* fix to handle flex desktop apps ([ab32e5c](https://github.com/opencadc/science-platform/commit/ab32e5c1b1a5144bbb0ca233906124ea92c41594))
* fix to remove metrics backend enabled flag ([a7f39b4](https://github.com/opencadc/science-platform/commit/a7f39b42fe3759fe2fd8a4a4e240b3f3abfe1d3c))
* force correct version for skaha release ([4e5d8a3](https://github.com/opencadc/science-platform/commit/4e5d8a356fad1c65efb155c082ec46e7e179954f))
* helm version ([2bfdb61](https://github.com/opencadc/science-platform/commit/2bfdb6121c86859417b3706e652918db29eadf2c))
* **helm:** add-only label migration on alpine/kubectl ([7db403f](https://github.com/opencadc/science-platform/commit/7db403f3b2b25ff0e3b463cf51c2496c3e1bfdb6))
* **helm:** allow Metrics egress to its namespace and any DNS resolver ([53094d1](https://github.com/opencadc/science-platform/commit/53094d136f26c01d01cf21b3c4775a94d93e7da5))
* **helm:** allow Metrics egress to its namespace and any DNS resolver ([a7afb90](https://github.com/opencadc/science-platform/commit/a7afb90d2ba092e741b188e0978275c02df647f0))
* **helm:** dual-label cutover before stripping canfar-net keys ([2654c19](https://github.com/opencadc/science-platform/commit/2654c193a15139e22a1c030cf8ffbf365d1b695a))
* **helm:** migrate canfar-job-fixed|flexible to canfar.net/flavor ([cd31a92](https://github.com/opencadc/science-platform/commit/cd31a922a860a133560469d09c33fe0519f2ca3b))
* **helm:** preserve metrics cache key across Argo CD syncs ([89f97d2](https://github.com/opencadc/science-platform/commit/89f97d28088ebfaced700dca4908dc6868b85ce9))
* **helm:** skip immutable Job pod template label patches ([c2355f0](https://github.com/opencadc/science-platform/commit/c2355f083e86d66c82e89ae2243367fcead90e15))
* hush the linter ([8f22340](https://github.com/opencadc/science-platform/commit/8f22340cfd2af8174753518bb64c835bfbfc5ed8))
* latest chart version ([4852fae](https://github.com/opencadc/science-platform/commit/4852fae08d2a569d8b80058862def0e850b1a9e4))
* **metrics:** dispatch release builds from component outputs ([5e1d28f](https://github.com/opencadc/science-platform/commit/5e1d28f5e5a788d3900bbef4af9b9ed3fbc83a51))
* **metrics:** fail fast on retired or placeholder settings and harden delivery ([5de97a5](https://github.com/opencadc/science-platform/commit/5de97a507d462056d2d46bd2351c1271f567fe10))
* **metrics:** repair release CI configuration ([cebf241](https://github.com/opencadc/science-platform/commit/cebf2414079ff1856f4a71ed21fb2dc10b85f9e3))
* **metrics:** serve two-stage snapshots through one refresher and correct Session reports ([d220810](https://github.com/opencadc/science-platform/commit/d22081071266a7a80884c280dd28a5f57640d750))
* properly set request and limit gpu value ([b7f73b5](https://github.com/opencadc/science-platform/commit/b7f73b544bd086a2454b87d6139e699aa36097d9))
* push edge build to ghcr ([fe60bfa](https://github.com/opencadc/science-platform/commit/fe60bfaaf1300f000737b1375ea8d17b9d22beb6))
* put rsa pub key in a secret ([134e43f](https://github.com/opencadc/science-platform/commit/134e43f6dee82336472d0f2eed3292e08fc70595))
* readme version ([8ca2f2a](https://github.com/opencadc/science-platform/commit/8ca2f2a3e8327b5c74566399e0a6b3f693566f67))
* **release-please:** configuration to have different release tracks for skaha & metrics ([0fa8e60](https://github.com/opencadc/science-platform/commit/0fa8e60630b9afbd08794739db2142332423b429))
* remove call to all sessions ([26cb96f](https://github.com/opencadc/science-platform/commit/26cb96fa0ab17e14a96d3bf85a566aeff03ac43d))
* remove dev file ([c9fd7ca](https://github.com/opencadc/science-platform/commit/c9fd7ca0bf64c7a878dbb20bf00869f177f20fad))
* remove ownership for fsgroup settings ([9814d16](https://github.com/opencadc/science-platform/commit/9814d161fbfac6fd001edde632eccfa590e44abe))
* remove swagger doc ([d9d3d10](https://github.com/opencadc/science-platform/commit/d9d3d10fb1cae1efd468f5908f09faf4003f0c45))
* renew fix ([cb0e241](https://github.com/opencadc/science-platform/commit/cb0e2416e681303da7448d742be992ae383694e0))
* renew fix ([1eb88b8](https://github.com/opencadc/science-platform/commit/1eb88b8d12bc99388e297e2ea1aeccacbab91be0))
* reset edge build to harbor ([c8e9eaf](https://github.com/opencadc/science-platform/commit/c8e9eaf62492d8476b4d2de45114242551840a28))
* run edge build on main pr ([2113e2a](https://github.com/opencadc/science-platform/commit/2113e2a16404de11a616ae4d54a9169d92552d28))
* **skaha:** accept stale and partial platform metrics reports ([0325176](https://github.com/opencadc/science-platform/commit/0325176488136eceb00fd5fae7435ad26252cbb2))
* **skaha:** align otel helm values ([d91b3d2](https://github.com/opencadc/science-platform/commit/d91b3d28c48f44115777d089b839588878ed57ac))
* **skaha:** allow `MetricsDAO` without metrics backend configured ([d8128b0](https://github.com/opencadc/science-platform/commit/d8128b074312a5534a3f69da636564db2847b3d3))
* **skaha:** allow MetricsDAO without Metrics backend (CADC-15967) ([c538a2f](https://github.com/opencadc/science-platform/commit/c538a2f4ab219476ae109cad4f88bb86fe64fff1))
* **skaha:** correct session name parameter ([6aa171d](https://github.com/opencadc/science-platform/commit/6aa171da30c4ea74a76dbc99c671f8c0adfc71b1))
* **skaha:** lazy Metrics DAO init and correct max RAM formatting ([6722f48](https://github.com/opencadc/science-platform/commit/6722f481fca02f34fc4b544d66399f74334960ed))
* **skaha:** pass through invalid millicore CPU strings in toCoreUnit ([960c1c1](https://github.com/opencadc/science-platform/commit/960c1c171150a25a69b06036830dfb0855969c09))
* **skaha:** repair CI after main merge ([e24e48a](https://github.com/opencadc/science-platform/commit/e24e48ab95af32928dce6e3c23af69626cfc2a8e))
* **skaha:** thread SessionLabelPlan through buildManifest shim ([42f4563](https://github.com/opencadc/science-platform/commit/42f45633308a3f3720268582186003f1e255d2e0))
* **skaha:** treat invalid platform CPU strings as zero cores ([930659c](https://github.com/opencadc/science-platform/commit/930659c05d3703084d95d3df31cb09c02a065575))
* small code change ([8158918](https://github.com/opencadc/science-platform/commit/8158918c238af85add016685210d042a2f78a5b3))
* small code fix for npe ([959264a](https://github.com/opencadc/science-platform/commit/959264a995bb6b97f28f64b10a20e26aeb5a1fdb))
* update desktop app launcher ([7ce3108](https://github.com/opencadc/science-platform/commit/7ce3108e96eb755a3099e590134e0636505bc348))
* update desktop app launcher ([601117a](https://github.com/opencadc/science-platform/commit/601117a6eeb2e9b24836fa65052323012f441b10))
* update group cache to prevent numerous gms calls ([d6ba8a8](https://github.com/opencadc/science-platform/commit/d6ba8a8500db1b0e1dfb77d8ccf34a0c1ac16d08))
* update integration tests ([1aafe32](https://github.com/opencadc/science-platform/commit/1aafe3294827428e71c12e8ac2f44470f332aab4))
* update integration tests ([9ba85ae](https://github.com/opencadc/science-platform/commit/9ba85aed9f5114bb6d217186b616d09e192838c1))
* update otel client ([6e2a25d](https://github.com/opencadc/science-platform/commit/6e2a25d47c57fa67ed54be9808c2c1d5903edd56))
* update resources to match within containers ([8b5658d](https://github.com/opencadc/science-platform/commit/8b5658d646096ffce9b676a7499867716db3ce15))
* update resources to match within containers ([256e34e](https://github.com/opencadc/science-platform/commit/256e34e31d1ae189fa802fc136d1e1873b1fb036))
* update to use labels in code ([ba0877e](https://github.com/opencadc/science-platform/commit/ba0877ecf26c893c5620f1a0e63580c197062aa6))
* use long to allow for greater size nanocore ([4fe59e7](https://github.com/opencadc/science-platform/commit/4fe59e7384a57b060116f741d78b184d87899052))
* use sha value for images ([0765e62](https://github.com/opencadc/science-platform/commit/0765e623b9b8020497113b35ace73a8a235d1d21))
* working around ci error when building helm chart ([90843e6](https://github.com/opencadc/science-platform/commit/90843e6e2693240570bbf8b24c4ec54ac35b5699))


### Reverts

* remove Jupyter session title configuration ([af9ef47](https://github.com/opencadc/science-platform/commit/af9ef4762653c93386d7ba5257cadda429e34ce2))
* remove Jupyter session title configuration ([7dd5c57](https://github.com/opencadc/science-platform/commit/7dd5c57f185e789c57e6ab0e6ce570ee71fe74f0))


### Miscellaneous Chores

* **main:** release 1.6.0 ([0b96f87](https://github.com/opencadc/science-platform/commit/0b96f87b97f787ae09a8bef3c78f6abb61bfb354))

## [1.5.0](https://github.com/opencadc/science-platform/compare/1.4.0...1.5.0) (2026-10-01)


### Features

* CANFAR Science Platform Grafana dashboards ([#1147](https://github.com/opencadc/science-platform/issues/1147)) ([faca289](https://github.com/opencadc/science-platform/commit/faca289eb5ae3da86f0342fcaef5a282e5078c49))
* **metrics:** add cached four-surface usage API ([#1181](https://github.com/opencadc/science-platform/issues/1181)) ([8fe82b2](https://github.com/opencadc/science-platform/commit/8fe82b2b8fa48f7a1932a6117e02ae08afa14362))
* show session names in browser titles ([038672c](https://github.com/opencadc/science-platform/commit/038672ce66d66d56c2b1e22fcbcf262bb5bc8360))
* show session names in browser titles ([7ffd984](https://github.com/opencadc/science-platform/commit/7ffd984b6f5c36a86066437d77634b57eb195088))


### Bug Fixes

* **dashboards:** OOM attribution, drilldown rework, and a consistency pass ([#1169](https://github.com/opencadc/science-platform/issues/1169)) ([d0d8a46](https://github.com/opencadc/science-platform/commit/d0d8a46885655bad5702bca53cd225ff64e674df))
* **dashboards:** query the instruments the metrics service exports ([fe51411](https://github.com/opencadc/science-platform/commit/fe51411ef5c438eb90d874dc6170b2335cfdc9fc))
* fix to expire cache in Redis when needed ([0541f88](https://github.com/opencadc/science-platform/commit/0541f88a9cffb7fd4697b06373c767733a49e1b0))
* **metrics:** fail fast on retired or placeholder settings and harden delivery ([5de97a5](https://github.com/opencadc/science-platform/commit/5de97a507d462056d2d46bd2351c1271f567fe10))
* **metrics:** serve two-stage snapshots through one refresher and correct Session reports ([d220810](https://github.com/opencadc/science-platform/commit/d22081071266a7a80884c280dd28a5f57640d750))
* working around ci error when building helm chart ([90843e6](https://github.com/opencadc/science-platform/commit/90843e6e2693240570bbf8b24c4ec54ac35b5699))

## [1.4.0](https://github.com/opencadc/science-platform/compare/1.3.0...1.4.0) (2026-07-31)


### Features

* add group cache to prevent gms calls and make fsgroup optional with warning ([5ea99e9](https://github.com/opencadc/science-platform/commit/5ea99e90091aac3eea6b298abbfb64938d8177f3))
* add permissions api support config with group access ([846bd18](https://github.com/opencadc/science-platform/commit/846bd18df7489617ab01bb65500c752f66b82cc1))
* add support for posix mapper cache ttl ([fe80bab](https://github.com/opencadc/science-platform/commit/fe80babec8c571a128842b4e7848ca956127e148))
* allow for different session authorizers ([c031183](https://github.com/opencadc/science-platform/commit/c0311839261a60f1aa7d7da5ec3d0f0abc53909d))
* first broken pass for replacing group authorization access ([e7e703d](https://github.com/opencadc/science-platform/commit/e7e703dea361e0cbd4f0b37cfefd99fcfcea1c4a))
* first pass to use configured resource requests ([40d7b7f](https://github.com/opencadc/science-platform/commit/40d7b7fa47ff8aa5671c61fd3decbce9c6b6f9d4))
* **helm:** add pre-upgrade job to migrate canfar-net session labels ([6c4186d](https://github.com/opencadc/science-platform/commit/6c4186de41d7d6a6a3ff05c51c866574e36198ab))
* implement session auth with existing group or remote service ([beb4083](https://github.com/opencadc/science-platform/commit/beb4083c342571f2509de36e1a261fe07af283c4))
* **metrics:** add configuration for metrics package with changelog and release settings ([954afb2](https://github.com/opencadc/science-platform/commit/954afb25f3cb0aea9b7641187f310d470d2da476))
* **metrics:** add Helm chart, Minikube scripts, and CI updates ([4af37e3](https://github.com/opencadc/science-platform/commit/4af37e31bc98db5df73b809bea1e9dddd930de06))
* **metrics:** add metrics pre-commit hook for automated checks ([7564d2d](https://github.com/opencadc/science-platform/commit/7564d2d710b0ab2e67a805c115b4e8e45eee4b69))
* **metrics:** implement CI/CD workflows for Metrics API, including linting, testing, and release automation ([38432e0](https://github.com/opencadc/science-platform/commit/38432e020d2081e4e43f30ea80dcc856ac7e92b4))
* **metrics:** Kueue Helm RBAC, Minikube helpers, and CI ([5b18b8d](https://github.com/opencadc/science-platform/commit/5b18b8d4718fa2544f53e0789800b3a9011f4842))
* **metrics:** M1 compose stack, prerequisites, CI and docs ([de0226d](https://github.com/opencadc/science-platform/commit/de0226ddea97b48d972a06389c06c2d2c1d47ea9))
* **metrics:** minikube smoke, Skaffold, and platform metrics cleanup ([90bb692](https://github.com/opencadc/science-platform/commit/90bb6920ff4c60fced228b7453138382040cfdab))
* **skaha:** add dummy MetricsDAO with platform metrics fixture ([c69f3c8](https://github.com/opencadc/science-platform/commit/c69f3c82eb270a036b40deb8e024a8acfbe78a30))
* **skaha:** add HTTP MetricsDAO for platform metrics backend ([b33dd65](https://github.com/opencadc/science-platform/commit/b33dd6516e10dfd07f0c9d6eda9a69a5be0bcd3c))
* **skaha:** add HTTP MetricsDAO for platform metrics backend ([a2e4b40](https://github.com/opencadc/science-platform/commit/a2e4b4072fd4b849f072e9881579fb7a503cc9fc))
* **skaha:** add MetricsDAO seam and platform metrics model ([ac7b82a](https://github.com/opencadc/science-platform/commit/ac7b82a4b1ad4d16de3297ffe4fc8486a0bc01d0))
* **skaha:** add SessionLabelPlan projections for launch labels ([ed61af2](https://github.com/opencadc/science-platform/commit/ed61af200887c9e6909cfbd5fbe7c9ff36884290))
* **skaha:** map platform metrics to ResourceStats cluster fields ([2788ddb](https://github.com/opencadc/science-platform/commit/2788ddb8bf3e0a1be885a8361aa8d82b9c88c7e6))
* **skaha:** OTel Java Agent ([e1c24e3](https://github.com/opencadc/science-platform/commit/e1c24e37a40d811c3b4826c742fdefed804948ee))
* **skaha:** platform stats session ceiling from LimitRange ([98bc3d5](https://github.com/opencadc/science-platform/commit/98bc3d50bd4215751248487f9a35d34c3556bc66))
* **skaha:** platform stats session ceiling from resource context file ([0e9996a](https://github.com/opencadc/science-platform/commit/0e9996af195d5b46d615d4800d1d92061ca6b234))
* **skaha:** return 503 when platform metrics backend fails ([bbfbb7d](https://github.com/opencadc/science-platform/commit/bbfbb7da4bbec2400da2d0c6920872311cf4b743))
* **skaha:** wire otel java agent ([d059d81](https://github.com/opencadc/science-platform/commit/d059d8128384a6b16d9b064764c3da67fe951ec1))
* **skaha:** wire platform stats cluster totals to dummy MetricsDAO ([14d8a87](https://github.com/opencadc/science-platform/commit/14d8a87ee3310b11ecda23ce5d64720e079d11f1))


### Bug Fixes

* accept current user or certificate for auth to storage ([d2d69df](https://github.com/opencadc/science-platform/commit/d2d69df1d2c9204de80aa94b10cc318cad015a97))
* add annotations support to skaha and javadoc ([f775d4c](https://github.com/opencadc/science-platform/commit/f775d4c5eb8bd7ccbefa5f4b88baff40b9f71933))
* add flex configuration for jobs ([d724d8a](https://github.com/opencadc/science-platform/commit/d724d8adecbe84c29a595dd1d77c85c4e9921ac8))
* add interactive view and remove running instances ([6116eea](https://github.com/opencadc/science-platform/commit/6116eeaf5d87306d3bc2fcdb34e628650e0d0095))
* add interactive view and remove running instances ([17819fd](https://github.com/opencadc/science-platform/commit/17819fdd9b50f649184ded0cce55034a58b66d8a))
* add papi config to reg properties ([099ca6b](https://github.com/opencadc/science-platform/commit/099ca6b187a91d2c82420fe2711982b34f0a8ce9))
* add patch job permission ([9b77dd9](https://github.com/opencadc/science-platform/commit/9b77dd9de8069cb5060e08ab45d9b83a9586d5c3))
* add the chart and storage papi updates ([62cdca8](https://github.com/opencadc/science-platform/commit/62cdca830efa72f560a42a82bfa57139caab774a))
* added group gid querying ([4bf7853](https://github.com/opencadc/science-platform/commit/4bf7853a9c941b27cd74e44ac7f23f08b44d909f))
* adjust fetch depth for ratchet ([f3a9dc8](https://github.com/opencadc/science-platform/commit/f3a9dc8d1e0f5d4c9784abb6b0505a172186f438))
* bug fix to use integers to represent thread counts ([98214ff](https://github.com/opencadc/science-platform/commit/98214ff9af60bc259cb92feb31b8f742d4ab0579))
* bug fix to use integers to represent thread counts ([7fd83ad](https://github.com/opencadc/science-platform/commit/7fd83ada0d822ca29e05f239d5cc74d81fd87182))
* build edge on ghcr ([8a495b3](https://github.com/opencadc/science-platform/commit/8a495b38812d9776eae2312825b973d040926505))
* **build:** metrics ([2f7154b](https://github.com/opencadc/science-platform/commit/2f7154b46430d7d874281db8f5e4a6ad67611c30))
* **build:** system ([8ec83b0](https://github.com/opencadc/science-platform/commit/8ec83b02417a3d5f1e5329be957b0f187c3c3e22))
* change default notebook image in int test ([879b215](https://github.com/opencadc/science-platform/commit/879b215b4c3b1c4495e7e2cb0b20a9107218ced0))
* chart version release ([39d6a2c](https://github.com/opencadc/science-platform/commit/39d6a2c007257b3b00cf8e2c52bd024e949b762f))
* **ci:** bound minikube smoke waits and image loads ([754b23c](https://github.com/opencadc/science-platform/commit/754b23ca824241ef76cc31372e620d6a0bad036d))
* **ci:** group Dependabot updates and unblock PR checks ([d6efd20](https://github.com/opencadc/science-platform/commit/d6efd20a9668a871024affae8fa6402ee51b9f1a))
* **ci:** group Dependabot updates and unblock PR checks ([7508c53](https://github.com/opencadc/science-platform/commit/7508c536ec14a7a6d6391b44a9a2d25198839a9d))
* **ci:** updated paths-filter action ([88e4b0b](https://github.com/opencadc/science-platform/commit/88e4b0baaa8b5a054b2168663ccdafa1ef709ba3))
* configure queue version ([d725e07](https://github.com/opencadc/science-platform/commit/d725e07b8a4cd6f7bc8c67d74a205412c7611692))
* create cluster role by default ([9524f99](https://github.com/opencadc/science-platform/commit/9524f99bc152f94706f5269f0452de3fef788ad0))
* ensure executor service is closed and remove heavy check in availability ([f83fb88](https://github.com/opencadc/science-platform/commit/f83fb88ccb0156382ed79d5bfc7bba2f911041ef))
* fix docker build ([f13ad09](https://github.com/opencadc/science-platform/commit/f13ad09a76c30b29117d5bd6afbcc75382bed312))
* fix for carta cookies ([3dedfbb](https://github.com/opencadc/science-platform/commit/3dedfbb487064e55afae576ff52423b9646d88e5))
* fix for carta cookies ([7d4f4e8](https://github.com/opencadc/science-platform/commit/7d4f4e8def85f8a1d47c1c3e0e3297570851ea7e))
* fix for how permissions api client is called and configured ([63bab4b](https://github.com/opencadc/science-platform/commit/63bab4bc0f4245bacc3834255d5527bd00bb7098))
* fix for how session denied access is conveyed ([953ae8d](https://github.com/opencadc/science-platform/commit/953ae8d997fc6ee9c3297e9ba09a91f55d9b1778))
* fix for how session denied access is conveyed ([100c6c0](https://github.com/opencadc/science-platform/commit/100c6c0aef57162a34911c1277b62e3983133c57))
* fix for int test ([bd0be3a](https://github.com/opencadc/science-platform/commit/bd0be3a7e8dcdb1bada04f0a9701639847ca19fc))
* fix for ssl cert upload ([b7c35bc](https://github.com/opencadc/science-platform/commit/b7c35bc690cfc3e1286cf2e095b1a81e3e535609))
* fix for ssl cert upload ([e189cc5](https://github.com/opencadc/science-platform/commit/e189cc559ff99af97d7fb11f46d3b3356f6dfaaf))
* fix for sym link applications ([a0e132f](https://github.com/opencadc/science-platform/commit/a0e132f551148e568755e4c04811f3a875130fa4))
* fix for sym link applications ([7df23bf](https://github.com/opencadc/science-platform/commit/7df23bf6a2d27957642f12cb127c087b4120a561))
* fix to add caching and fix call to cavern ([5e51114](https://github.com/opencadc/science-platform/commit/5e51114fa8ab6b04611b83c14c5152690146f604))
* fix to handle flex desktop apps ([ab32e5c](https://github.com/opencadc/science-platform/commit/ab32e5c1b1a5144bbb0ca233906124ea92c41594))
* fix to reduce calls to posix mapper ([03e2c95](https://github.com/opencadc/science-platform/commit/03e2c95c921e3c031073852ff44cee7846a3dbf9))
* force correct version for skaha release ([4e5d8a3](https://github.com/opencadc/science-platform/commit/4e5d8a356fad1c65efb155c082ec46e7e179954f))
* **helm:** add-only label migration on alpine/kubectl ([7db403f](https://github.com/opencadc/science-platform/commit/7db403f3b2b25ff0e3b463cf51c2496c3e1bfdb6))
* **helm:** dual-label cutover before stripping canfar-net keys ([2654c19](https://github.com/opencadc/science-platform/commit/2654c193a15139e22a1c030cf8ffbf365d1b695a))
* **helm:** migrate canfar-job-fixed|flexible to canfar.net/flavor ([cd31a92](https://github.com/opencadc/science-platform/commit/cd31a922a860a133560469d09c33fe0519f2ca3b))
* **helm:** skip immutable Job pod template label patches ([c2355f0](https://github.com/opencadc/science-platform/commit/c2355f083e86d66c82e89ae2243367fcead90e15))
* hush the linter ([8f22340](https://github.com/opencadc/science-platform/commit/8f22340cfd2af8174753518bb64c835bfbfc5ed8))
* latest chart version ([4852fae](https://github.com/opencadc/science-platform/commit/4852fae08d2a569d8b80058862def0e850b1a9e4))
* limit range check fixes' ([ec2549d](https://github.com/opencadc/science-platform/commit/ec2549da081219cbc71abdce0310da54a630a782))
* make backward compatible with existing desktop launch ([a2e9c20](https://github.com/opencadc/science-platform/commit/a2e9c20d49f1cae750dca38b2561faa185698ff3))
* **metrics:** dispatch release builds from component outputs ([5e1d28f](https://github.com/opencadc/science-platform/commit/5e1d28f5e5a788d3900bbef4af9b9ed3fbc83a51))
* **metrics:** repair release CI configuration ([cebf241](https://github.com/opencadc/science-platform/commit/cebf2414079ff1856f4a71ed21fb2dc10b85f9e3))
* move display number to deployment ([b5cb703](https://github.com/opencadc/science-platform/commit/b5cb7032f9a892cbda769dc3e66e70e73fcdab52))
* not rely on instances from the stats ([36739ff](https://github.com/opencadc/science-platform/commit/36739ff1217de41cf94cdee528598e5667c30a75))
* proper writing of client cert ([d6da0c4](https://github.com/opencadc/science-platform/commit/d6da0c4046ff19ce5b103e897cad505d3b5f529f))
* proper writing of client cert ([4e7e9db](https://github.com/opencadc/science-platform/commit/4e7e9dbb1e8d25b2c64ab7651473b84ac5b620d2))
* properly set request and limit gpu value ([b7f73b5](https://github.com/opencadc/science-platform/commit/b7f73b544bd086a2454b87d6139e699aa36097d9))
* push edge build to ghcr ([fe60bfa](https://github.com/opencadc/science-platform/commit/fe60bfaaf1300f000737b1375ea8d17b9d22beb6))
* put rsa pub key in a secret ([134e43f](https://github.com/opencadc/science-platform/commit/134e43f6dee82336472d0f2eed3292e08fc70595))
* readme version ([8ca2f2a](https://github.com/opencadc/science-platform/commit/8ca2f2a3e8327b5c74566399e0a6b3f693566f67))
* **release-please:** configuration to have different release tracks for skaha & metrics ([0fa8e60](https://github.com/opencadc/science-platform/commit/0fa8e60630b9afbd08794739db2142332423b429))
* remove dev file ([c9fd7ca](https://github.com/opencadc/science-platform/commit/c9fd7ca0bf64c7a878dbb20bf00869f177f20fad))
* remove old carta references ([9e021e6](https://github.com/opencadc/science-platform/commit/9e021e688637095207355ccdc60e3924822aae80))
* remove ownership for fsgroup settings ([9814d16](https://github.com/opencadc/science-platform/commit/9814d161fbfac6fd001edde632eccfa590e44abe))
* rename env var ([b5c57ef](https://github.com/opencadc/science-platform/commit/b5c57ef24d8bc5f5797b34e41929f41d7de1fb41))
* renew fix ([cb0e241](https://github.com/opencadc/science-platform/commit/cb0e2416e681303da7448d742be992ae383694e0))
* renew fix ([1eb88b8](https://github.com/opencadc/science-platform/commit/1eb88b8d12bc99388e297e2ea1aeccacbab91be0))
* reset edge build to harbor ([c8e9eaf](https://github.com/opencadc/science-platform/commit/c8e9eaf62492d8476b4d2de45114242551840a28))
* restore stats schema for context endpoint ([593b7f3](https://github.com/opencadc/science-platform/commit/593b7f3591fe883bf70369d2d6e13803958a3b38))
* run edge build on main pr ([2113e2a](https://github.com/opencadc/science-platform/commit/2113e2a16404de11a616ae4d54a9169d92552d28))
* run the desktop image ([8307990](https://github.com/opencadc/science-platform/commit/8307990e7894e7e4be27cabbe3d2238dccc225e4))
* **skaha:** align otel helm values ([d91b3d2](https://github.com/opencadc/science-platform/commit/d91b3d28c48f44115777d089b839588878ed57ac))
* **skaha:** allow `MetricsDAO` without metrics backend configured ([d8128b0](https://github.com/opencadc/science-platform/commit/d8128b074312a5534a3f69da636564db2847b3d3))
* **skaha:** allow MetricsDAO without Metrics backend (CADC-15967) ([c538a2f](https://github.com/opencadc/science-platform/commit/c538a2f4ab219476ae109cad4f88bb86fe64fff1))
* **skaha:** correct session name parameter ([6aa171d](https://github.com/opencadc/science-platform/commit/6aa171da30c4ea74a76dbc99c671f8c0adfc71b1))
* **skaha:** lazy Metrics DAO init and correct max RAM formatting ([6722f48](https://github.com/opencadc/science-platform/commit/6722f481fca02f34fc4b544d66399f74334960ed))
* **skaha:** pass through invalid millicore CPU strings in toCoreUnit ([960c1c1](https://github.com/opencadc/science-platform/commit/960c1c171150a25a69b06036830dfb0855969c09))
* **skaha:** repair CI after main merge ([e24e48a](https://github.com/opencadc/science-platform/commit/e24e48ab95af32928dce6e3c23af69626cfc2a8e))
* **skaha:** thread SessionLabelPlan through buildManifest shim ([42f4563](https://github.com/opencadc/science-platform/commit/42f45633308a3f3720268582186003f1e255d2e0))
* **skaha:** treat invalid platform CPU strings as zero cores ([930659c](https://github.com/opencadc/science-platform/commit/930659c05d3703084d95d3df31cb09c02a065575))
* small code change ([8158918](https://github.com/opencadc/science-platform/commit/8158918c238af85add016685210d042a2f78a5b3))
* small code fix for npe ([959264a](https://github.com/opencadc/science-platform/commit/959264a995bb6b97f28f64b10a20e26aeb5a1fdb))
* small fixes ([b21a249](https://github.com/opencadc/science-platform/commit/b21a2498a473b0c8966c9067288a10e6ef47fdf3))
* update desktop app launcher ([7ce3108](https://github.com/opencadc/science-platform/commit/7ce3108e96eb755a3099e590134e0636505bc348))
* update desktop app launcher ([601117a](https://github.com/opencadc/science-platform/commit/601117a6eeb2e9b24836fa65052323012f441b10))
* update group cache to prevent numerous gms calls ([d6ba8a8](https://github.com/opencadc/science-platform/commit/d6ba8a8500db1b0e1dfb77d8ccf34a0c1ac16d08))
* update integration tests ([9ba85ae](https://github.com/opencadc/science-platform/commit/9ba85aed9f5114bb6d217186b616d09e192838c1))
* update resources to match within containers ([8b5658d](https://github.com/opencadc/science-platform/commit/8b5658d646096ffce9b676a7499867716db3ce15))
* update resources to match within containers ([256e34e](https://github.com/opencadc/science-platform/commit/256e34e31d1ae189fa802fc136d1e1873b1fb036))
* update to use labels in code ([ba0877e](https://github.com/opencadc/science-platform/commit/ba0877ecf26c893c5620f1a0e63580c197062aa6))
* use redis expiration cache for uids and gids ([9d270e7](https://github.com/opencadc/science-platform/commit/9d270e7a53a97c54f6903564ad41aa26ef43ad15))
* use redis expiration cache for uids and gids ([dc1c936](https://github.com/opencadc/science-platform/commit/dc1c936eee97dd3ba642f7116623c483c7a699ab))
* use sha value for images ([0765e62](https://github.com/opencadc/science-platform/commit/0765e623b9b8020497113b35ace73a8a235d1d21))

## [1.2.1](https://github.com/opencadc/science-platform/compare/1.2.0...1.2.1) (2026-03-03)


### Bug Fixes

* bug fix to use integers to represent thread counts ([98214ff](https://github.com/opencadc/science-platform/commit/98214ff9af60bc259cb92feb31b8f742d4ab0579))
* bug fix to use integers to represent thread counts ([7fd83ad](https://github.com/opencadc/science-platform/commit/7fd83ada0d822ca29e05f239d5cc74d81fd87182))

## [1.2.0](https://github.com/opencadc/science-platform/compare/1.1.7...1.2.0) (2026-02-26)


### Features

* first pass to use configured resource requests ([40d7b7f](https://github.com/opencadc/science-platform/commit/40d7b7fa47ff8aa5671c61fd3decbce9c6b6f9d4))


### Bug Fixes

* add flex configuration for jobs ([d724d8a](https://github.com/opencadc/science-platform/commit/d724d8adecbe84c29a595dd1d77c85c4e9921ac8))
* adjust fetch depth for ratchet ([f3a9dc8](https://github.com/opencadc/science-platform/commit/f3a9dc8d1e0f5d4c9784abb6b0505a172186f438))
* build edge on ghcr ([8a495b3](https://github.com/opencadc/science-platform/commit/8a495b38812d9776eae2312825b973d040926505))
* fix docker build ([f13ad09](https://github.com/opencadc/science-platform/commit/f13ad09a76c30b29117d5bd6afbcc75382bed312))
* fix to handle flex desktop apps ([ab32e5c](https://github.com/opencadc/science-platform/commit/ab32e5c1b1a5144bbb0ca233906124ea92c41594))
* limit range check fixes' ([ec2549d](https://github.com/opencadc/science-platform/commit/ec2549da081219cbc71abdce0310da54a630a782))
* make backward compatible with existing desktop launch ([a2e9c20](https://github.com/opencadc/science-platform/commit/a2e9c20d49f1cae750dca38b2561faa185698ff3))
* move display number to deployment ([b5cb703](https://github.com/opencadc/science-platform/commit/b5cb7032f9a892cbda769dc3e66e70e73fcdab52))
* push edge build to ghcr ([fe60bfa](https://github.com/opencadc/science-platform/commit/fe60bfaaf1300f000737b1375ea8d17b9d22beb6))
* remove old carta references ([9e021e6](https://github.com/opencadc/science-platform/commit/9e021e688637095207355ccdc60e3924822aae80))
* reset edge build to harbor ([c8e9eaf](https://github.com/opencadc/science-platform/commit/c8e9eaf62492d8476b4d2de45114242551840a28))
* run edge build on main pr ([2113e2a](https://github.com/opencadc/science-platform/commit/2113e2a16404de11a616ae4d54a9169d92552d28))
* run the desktop image ([8307990](https://github.com/opencadc/science-platform/commit/8307990e7894e7e4be27cabbe3d2238dccc225e4))

## [1.1.7](https://github.com/opencadc/science-platform/compare/1.1.6...1.1.7) (2025-11-26)


### Bug Fixes

* proper writing of client cert ([d6da0c4](https://github.com/opencadc/science-platform/commit/d6da0c4046ff19ce5b103e897cad505d3b5f529f))
* proper writing of client cert ([4e7e9db](https://github.com/opencadc/science-platform/commit/4e7e9dbb1e8d25b2c64ab7651473b84ac5b620d2))

## [1.1.6](https://github.com/opencadc/science-platform/compare/1.1.5...1.1.6) (2025-11-25)


### Bug Fixes

* fix for ssl cert upload ([b7c35bc](https://github.com/opencadc/science-platform/commit/b7c35bc690cfc3e1286cf2e095b1a81e3e535609))
* fix for ssl cert upload ([e189cc5](https://github.com/opencadc/science-platform/commit/e189cc559ff99af97d7fb11f46d3b3356f6dfaaf))

## [1.1.5](https://github.com/opencadc/science-platform/compare/1.1.4...1.1.5) (2025-11-25)


### Bug Fixes

* change default notebook image in int test ([879b215](https://github.com/opencadc/science-platform/commit/879b215b4c3b1c4495e7e2cb0b20a9107218ced0))
* ensure executor service is closed and remove heavy check in availability ([f83fb88](https://github.com/opencadc/science-platform/commit/f83fb88ccb0156382ed79d5bfc7bba2f911041ef))
* not rely on instances from the stats ([36739ff](https://github.com/opencadc/science-platform/commit/36739ff1217de41cf94cdee528598e5667c30a75))
* restore stats schema for context endpoint ([593b7f3](https://github.com/opencadc/science-platform/commit/593b7f3591fe883bf70369d2d6e13803958a3b38))

## [1.1.4](https://github.com/opencadc/science-platform/compare/1.1.3...1.1.4) (2025-11-17)


### Bug Fixes

* add interactive view and remove running instances ([6116eea](https://github.com/opencadc/science-platform/commit/6116eeaf5d87306d3bc2fcdb34e628650e0d0095))
* add interactive view and remove running instances ([17819fd](https://github.com/opencadc/science-platform/commit/17819fdd9b50f649184ded0cce55034a58b66d8a))

## [1.1.3](https://github.com/opencadc/science-platform/compare/1.1.2...1.1.3) (2025-11-13)


### Bug Fixes

* use redis expiration cache for uids and gids ([9d270e7](https://github.com/opencadc/science-platform/commit/9d270e7a53a97c54f6903564ad41aa26ef43ad15))
* use redis expiration cache for uids and gids ([dc1c936](https://github.com/opencadc/science-platform/commit/dc1c936eee97dd3ba642f7116623c483c7a699ab))

## [1.1.2](https://github.com/opencadc/science-platform/compare/1.1.1...1.1.2) (2025-10-23)


### Bug Fixes

* fix for properly querying sessions from status ([5d5dc09](https://github.com/opencadc/science-platform/commit/5d5dc097a4962c6d406a6ca2be3cd6880d469d46))
* fix for properly querying sessions from status ([a15ff96](https://github.com/opencadc/science-platform/commit/a15ff965193816d1799c6ee7d01df6ef1e6d0b6a))
* remove notnull dependency ([8a424f0](https://github.com/opencadc/science-platform/commit/8a424f060a8ccb83e4c67bee95a19f51c13444be))

## [1.1.1](https://github.com/opencadc/science-platform/compare/1.1.0...1.1.1) (2025-10-16)


### Bug Fixes

* fix to start minimum values at 1 ([f6dd34c](https://github.com/opencadc/science-platform/commit/f6dd34c85c5bbc6298a98297d102950fda73f03f))
* fix to start minimum values at 1 ([c653b7f](https://github.com/opencadc/science-platform/commit/c653b7f8c7e134b0283a6fbc592a3748d941cddc))

## [1.1.0](https://github.com/opencadc/science-platform/compare/1.0.4...1.1.0) (2025-10-10)


### Features

* final test pass for limit range ([d7388db](https://github.com/opencadc/science-platform/commit/d7388dbe1c4ec77197d7a37c2c3cd3869dccc00e))
* remove minimum values from limit range ([6f92e4d](https://github.com/opencadc/science-platform/commit/6f92e4d4a6e1e83d5d8889a7b028cdc58e4019bc))


### Bug Fixes

* fix auto build and jdk versions ([8979b5d](https://github.com/opencadc/science-platform/commit/8979b5d2b4be399d6b146d17b303ff5c2e8b6668))

## [1.0.4](https://github.com/opencadc/science-platform/compare/1.0.3...1.0.4) (2025-09-29)


### Bug Fixes

* fix integration tests and correct status returned ([9fe4a9d](https://github.com/opencadc/science-platform/commit/9fe4a9d76b532b0208b7a116927e30d737b490df))
* more int test fixes and refactoring ([3074767](https://github.com/opencadc/science-platform/commit/30747674471c6babf00c642873edf5b8aae0df9d))
* some null rework ([0b6e648](https://github.com/opencadc/science-platform/commit/0b6e64878942b5292f62288bc62f8a9364f31f96))

## [1.0.3](https://github.com/opencadc/science-platform/compare/1.0.2...1.0.3) (2025-09-15)


### Bug Fixes

* fix typo in field member and method name ([faaa5bd](https://github.com/opencadc/science-platform/commit/faaa5bde8a0ebac8c8c62008c3d33c40d7cb0cfa))
* fix typo in field member and method name ([299657b](https://github.com/opencadc/science-platform/commit/299657bc85228adccb4c637eacc5db2fe465e360))
* remove filter for active jobs ([9e1b1e3](https://github.com/opencadc/science-platform/commit/9e1b1e360c5c908bd93c5552aaba739cecddf5fe))

## [1.0.2](https://github.com/opencadc/science-platform/compare/1.0.1...1.0.2) (2025-09-10)


### Bug Fixes

* fix imports ([fcea0e7](https://github.com/opencadc/science-platform/commit/fcea0e7f9d1e654c9bdcd7d8f906f1030ac1d981))
* fix to report requested gpus ([1f7ec51](https://github.com/opencadc/science-platform/commit/1f7ec51182c32e970c324b8d453f8ea22e6a7ae8))

## [1.0.1](https://github.com/opencadc/science-platform/compare/1.0.0...1.0.1) (2025-09-10)


### Bug Fixes

* fix for gpu count in desktop apps ([aab5375](https://github.com/opencadc/science-platform/commit/aab5375c5ca0be2b36c0050b6f17ce1d05a49c41))
* only check for active jobs ([0349828](https://github.com/opencadc/science-platform/commit/03498280a7ac699affc6b877b0239d1d585fdca7))
* only check for active jobs ([6970111](https://github.com/opencadc/science-platform/commit/697011199de201f7a495079348286e4fcdd29888))

## [1.0.0](https://github.com/opencadc/science-platform/compare/0.30.1...1.0.0) (2025-09-08)


### ⚠ BREAKING CHANGES

* CSP2025.1

### Features

* force version update ([aad77fe](https://github.com/opencadc/science-platform/commit/aad77fed67b80c566c36804842fef330d0b82b76))


### Bug Fixes

* add ownership to desktop apps to attach for removal when desktop deleted ([cd97620](https://github.com/opencadc/science-platform/commit/cd97620c982634ad6f35844f0def25497d055cbb))
* cleanup and fix output of resources ([f80d22a](https://github.com/opencadc/science-platform/commit/f80d22a3bc358b9a464e070a3ec1a090d1a4658f))
* code coverage for repetitive code ([1e40686](https://github.com/opencadc/science-platform/commit/1e40686df94991f88f682d1e2769fcf188701e16))
* code rework and modify resource usage based on flex or fixed ([4c16def](https://github.com/opencadc/science-platform/commit/4c16def41a35db8c61e506908f8282a1fcb50537))
* efficient type load from job ([27ad6c4](https://github.com/opencadc/science-platform/commit/27ad6c4cc31ef563311ac40f5ee92e4d9a65fa87))
* improvements for delete action and availability ([b8a0daf](https://github.com/opencadc/science-platform/commit/b8a0dafc0552f678d164bb277831d4634ee5dbe2))
* remove local dockerfile ([fd984f2](https://github.com/opencadc/science-platform/commit/fd984f2273a6fe473298dff0ccb611ebcde40416))
* spotless linter changes ([b305310](https://github.com/opencadc/science-platform/commit/b30531089a25fb75d35dfa1623ecd3b09b82b92a))
* updates for job deletions and unused code ([8306978](https://github.com/opencadc/science-platform/commit/83069788974167ef7651662012fa9fa92d890ee7))

## [0.30.1](https://github.com/opencadc/science-platform/compare/0.30.0...0.30.1) (2025-08-15)


### Bug Fixes

* **add-separate-endpoints-for-v1-skaha-in-capabilities:** Transition … ([a9f95ad](https://github.com/opencadc/science-platform/commit/a9f95ad277b6ce12683a2f4a7b65dd3ac00e1dbd))
* **add-separate-endpoints-for-v1-skaha-in-capabilities:** Transition to capabilities file with entry for each endpoint ([88ba95e](https://github.com/opencadc/science-platform/commit/88ba95ee6fc8a05f6f17ced6c68ca4e9649484c8))
* **capabilities.xml:** switch previous capabilities entry back to skaha/v0 ([039e95a](https://github.com/opencadc/science-platform/commit/039e95a9d8cf294c265cf71699a037fff5a63b2c))
* **capabilities.xml:** switch previous capabilities entry back to skaha/v0 ([35df58d](https://github.com/opencadc/science-platform/commit/35df58dfa5b2fea838c916ac92c59168d385b004))
* **style:** lint ([15b758c](https://github.com/opencadc/science-platform/commit/15b758c00e99aecd92ae1c289a43954373f9b1f0))

## [0.30.0](https://github.com/opencadc/science-platform/compare/0.29.2...0.30.0) (2025-08-13)


### Features

* fix checkstyle ([7f444cd](https://github.com/opencadc/science-platform/commit/7f444cd7ffd7241b740e4afa1e87736e7ffc69d0))
* fix checkstyle ([db556f8](https://github.com/opencadc/science-platform/commit/db556f83093fe5a2e11950a25d5dbb2034383850))
* revert param name to 'type' ([464a78b](https://github.com/opencadc/science-platform/commit/464a78bcd64bd7cd8879185a432cf7d4cdf87596))

## [0.29.2](https://github.com/opencadc/science-platform/compare/0.29.1...0.29.2) (2025-08-01)


### Bug Fixes

* reduce sockets to redis cache ([6aa5471](https://github.com/opencadc/science-platform/commit/6aa5471cf4606a13f4635f64292f9b0576fc1898))
* reduce sockets to redis cache ([63dbbf7](https://github.com/opencadc/science-platform/commit/63dbbf7679bddc38768a5372313fd33b83a8bfaf))

## [0.29.1](https://github.com/opencadc/science-platform/compare/0.29.0...0.29.1) (2025-07-18)


### Bug Fixes

* docker and build updates for new gradle 8 and jdk 21 ([c15a212](https://github.com/opencadc/science-platform/commit/c15a212143f0a218951c48c644481d8db80a02c8))
* docker and build updates for new gradle 8 and jdk 21 ([8e0d7f7](https://github.com/opencadc/science-platform/commit/8e0d7f7c5dbc4f6577faa0fe09b020fa6bd627a9))
* set defaults appropriately when no resources requested ([135f6c3](https://github.com/opencadc/science-platform/commit/135f6c3c4a31b68982305d6b240d14216f54e97d))

## [0.29.0](https://github.com/opencadc/science-platform/compare/0.28.1...0.29.0) (2025-05-28)


### Features

* Add javadoc to userVolumeUtils methods ([624fe11](https://github.com/opencadc/science-platform/commit/624fe11e6be6e950c5437ae765ae8e78ee4eebd5))
* Add tests for isPrepareData ([152bc66](https://github.com/opencadc/science-platform/commit/152bc66284785bb5c3209f83d0f1fedc35971898))
* Add tests for userDatasetsRootPath ([1586d27](https://github.com/opencadc/science-platform/commit/1586d27c7c4b9948929a62b4a6fcb20466b46a8a))
* removed default path for USER_DATASETS_ROOT_PATH ([b9605ce](https://github.com/opencadc/science-platform/commit/b9605ce635c347cfa215462351fc3d4df0c38ac9))
* Use parseBoolean for prepareDataEnabled flag ([b1e1823](https://github.com/opencadc/science-platform/commit/b1e182347be8e8cc223d3cecc758d5dcc7d7f1ed))


### Bug Fixes

* fix pipeline ([78db05e](https://github.com/opencadc/science-platform/commit/78db05edce4f5330433a74e241ce712c71985744))
* linter issues ([ed497b7](https://github.com/opencadc/science-platform/commit/ed497b7351fbcb74ae6440fb6600f7225d067945))

## [0.28.1](https://github.com/opencadc/science-platform/compare/0.28.0...0.28.1) (2025-05-08)


### Bug Fixes

* **dockerfile:** updated dnf-plugins-core to v4.10.1-1.fc40 ([e9e103c](https://github.com/opencadc/science-platform/commit/e9e103c63860e0e9d31fdd57098e3c99e8651490))
* **dockerfile:** updated dnf-plugins-core to v4.10.1-1.fc40 ([01e1157](https://github.com/opencadc/science-platform/commit/01e11578f22c79eba7bf0536ddf7237f7d8f4e0f))

## [0.28.0](https://github.com/opencadc/science-platform/compare/0.27.9...0.28.0) (2025-05-08)


### Features

* **firefly:** added firefly session and connectURL modifications ([994b308](https://github.com/opencadc/science-platform/commit/994b308127a94fee1d4f990f3dff90e4bca03b1a))

## [0.27.9](https://github.com/opencadc/science-platform/compare/0.27.8...0.27.9) (2025-04-10)


### Bug Fixes

* properly read harbor hosts ([cf6df87](https://github.com/opencadc/science-platform/commit/cf6df879c9747597cf667f332c61165780e50e19))
* properly read harbor hosts ([5c07283](https://github.com/opencadc/science-platform/commit/5c07283ebc166b81863644c124b00e1de555b1a9))

## [0.27.8](https://github.com/opencadc/science-platform/compare/0.27.7...0.27.8) (2025-03-14)


### Bug Fixes

* correct queue lookup on init ([29ab8b0](https://github.com/opencadc/science-platform/commit/29ab8b02be7d4d17a988c00423709c6e041a7b82))
* correct queue lookup on init ([86a6cc0](https://github.com/opencadc/science-platform/commit/86a6cc0024b026d899411e77ca638336d0e93359))

## [0.27.7](https://github.com/opencadc/science-platform/compare/0.27.6...0.27.7) (2025-03-12)


### Bug Fixes

* fix for proper kueue checking ([f57a516](https://github.com/opencadc/science-platform/commit/f57a516d4a87788d7530579973f154ad3262ce8f))
* fix for proper kueue checking ([5d188df](https://github.com/opencadc/science-platform/commit/5d188dff85c44928a9439ba8175490aab802eb64))

## [0.27.6](https://github.com/opencadc/science-platform/compare/0.27.5...0.27.6) (2025-03-11)


### Bug Fixes

* merge main and resolve conflicts ([93e0551](https://github.com/opencadc/science-platform/commit/93e0551c70421d6968cc614f0ec227555428df9d))
* merge main with conflicts ([31375e0](https://github.com/opencadc/science-platform/commit/31375e010662688c671b4afce597bfa1892cfaa7))
* new kubernetes client version in dockerfile ([bda6626](https://github.com/opencadc/science-platform/commit/bda6626c7809f77a8d047ab2f8c55046c4f5c06c))
* remove old switch that causes warning or error in logs ([be90450](https://github.com/opencadc/science-platform/commit/be904505bf28fb641da39c32c113255ecbd84718))

## [0.27.5](https://github.com/opencadc/science-platform/compare/0.27.4...0.27.5) (2025-02-13)


### Bug Fixes

* last testing ([93f8dc2](https://github.com/opencadc/science-platform/commit/93f8dc27d7c956e3ffb05a0896f711bdcd6a0f7b))
* review rework and cleanup ([ce53b69](https://github.com/opencadc/science-platform/commit/ce53b6995db4595a12fe346b2dac71e9d989031c))
* some refactoring and setup of owner reference to cascade deletes ([69939f0](https://github.com/opencadc/science-platform/commit/69939f0841ebb5d0508a31ac4570795cc29b028c))

## [0.27.4](https://github.com/opencadc/science-platform/compare/0.27.3...0.27.4) (2025-02-06)


### Bug Fixes

* use java api to merge image pull secret if present or omit otherwise ([d5f3374](https://github.com/opencadc/science-platform/commit/d5f3374f70a5f4bf03dfd2335a9dad2549e83a40))

## [0.27.3](https://github.com/opencadc/science-platform/compare/0.27.2...0.27.3) (2025-02-04)


### Bug Fixes

* re add the swagger documentation ([1911713](https://github.com/opencadc/science-platform/commit/19117136a0e38dae3724d76b2ad2bfa118f7d2c1))

## [0.27.2](https://github.com/opencadc/science-platform/compare/0.27.1...0.27.2) (2025-02-03)


### Bug Fixes

* correct hostnames for desktop and all areas ([3809f32](https://github.com/opencadc/science-platform/commit/3809f321a26fbf25ebef5592ce2084c7f44e7256))

## [0.27.1](https://github.com/opencadc/science-platform/compare/0.27.0...0.27.1) (2025-01-24)


### Bug Fixes

* correct package version of kubernetes-client in dockerfile ([4e955d8](https://github.com/opencadc/science-platform/commit/4e955d8b89d2b26063e2f5b3d260485f86e4ec22))

## [0.27.0](https://github.com/opencadc/science-platform/compare/0.26.3...0.27.0) (2025-01-24)


### Features

* add configuration for separate hostname for sessions in workload ([5ee71f8](https://github.com/opencadc/science-platform/commit/5ee71f835248d14015832348f9000c9761447d2e))


### Bug Fixes

* remove unused dockerfile ([0ba1a2a](https://github.com/opencadc/science-platform/commit/0ba1a2a67fb13621ee4128ab63a7bf4cd2cc3cbb))

## [0.26.3](https://github.com/opencadc/science-platform/compare/0.26.2...0.26.3) (2025-01-08)


### Bug Fixes

* fix for inaccessible private field for pre commit ([52b590a](https://github.com/opencadc/science-platform/commit/52b590ad54389dcc95c390d0ea667b6621753c4d))
* hush the pre commit linter ([2e2bdb7](https://github.com/opencadc/science-platform/commit/2e2bdb7a1ec9468adae1e95b383312ba43ec2a16))
* test fixes ([3fddb8d](https://github.com/opencadc/science-platform/commit/3fddb8d3a339979e6772065973a04cc6fd3d11f5))
* trying to fix precommit ([ac86114](https://github.com/opencadc/science-platform/commit/ac86114c426a82603548d1bb68354ca099ff3459))
* trying to hush the linter precommit ([21ba10c](https://github.com/opencadc/science-platform/commit/21ba10c679a9fed9b72bb07d154c9377353532d6))

## [0.26.2](https://github.com/opencadc/science-platform/compare/0.26.1...0.26.2) (2024-12-23)


### Bug Fixes

* move deployment for helm charts to deployments repository and fix skaha dockerfile ([d5b20d7](https://github.com/opencadc/science-platform/commit/d5b20d7456200d48e4ccd574f1d62ab4d8ded6ba))

## [0.26.1](https://github.com/opencadc/science-platform/compare/0.26.0...0.26.1) (2024-12-09)


### Bug Fixes

* **build:** updated kubernetes-cli ([f2cd298](https://github.com/opencadc/science-platform/commit/f2cd29899a7f09b2d907705b1853814798576b30))
* **gha:** commit check now does not try to post a pr comment, this is broken due to security reason when opening a pr from a fork ([5510bcf](https://github.com/opencadc/science-platform/commit/5510bcf6a94c628597156fced25d7892f5c2dba7))
* **style:** linted code of conduct and contribution page ([87a267d](https://github.com/opencadc/science-platform/commit/87a267d4f1810afda8e130669a8da16916341022))

## [0.26.0](https://github.com/opencadc/science-platform/compare/v0.25.0...0.26.0) (2024-11-26)


### Features

* **dependabot:** added automated checks for github actions and docker configs ([98e8341](https://github.com/opencadc/science-platform/commit/98e8341050ad92292ddaddea289170d2bb39670e))
* **gha:** added a new action to check for commit msg compliance ([47b0419](https://github.com/opencadc/science-platform/commit/47b0419a5869bae3c35808c48ab245d656b0b87c))
* **pre-commit:** added base pre-commit config ([807e5f5](https://github.com/opencadc/science-platform/commit/807e5f56fede5513ec19faf25b5df019941da391))
* **pre-commit:** added pre-commit config and checks for the repo ([a522163](https://github.com/opencadc/science-platform/commit/a5221639b9f23173a18e2a414e367840f17650f5))


### Bug Fixes

* **build:** fixed the build to be referenced to the base of the repo rather than dir:skaha ([2d6b60a](https://github.com/opencadc/science-platform/commit/2d6b60a3e0cc1f1c13d60fbf38a61d6eee161060))
* **config:** update to the pre-commit config ([41776f5](https://github.com/opencadc/science-platform/commit/41776f56b07963a3126edc9f94144dfb825b83ec))
* **gha:** cosign signing is not only done on sha digest, rather than tags, e.g. latest, vX.X.X etc ([9cfc1f5](https://github.com/opencadc/science-platform/commit/9cfc1f5b06283357705c885bc780551aee82dc2c))
* **gha:** edge builds are now only triggered when pushed to main ([e1183bf](https://github.com/opencadc/science-platform/commit/e1183bf9ecb0c1a1d2e64331a33eb069c5640245))
* **gha:** fix for cosign action to to properly sign the digest ([b57b945](https://github.com/opencadc/science-platform/commit/b57b9451ac2dfee6dfd95e3d3bffc32c0c2fa322))
* **gha:** fixed for release build cosign ([2f2c79c](https://github.com/opencadc/science-platform/commit/2f2c79cc91b28796bf232bd70bb929c98ce2d237))
* **gha:** release steps are now only run after a push to main, and not on pr events ([c5863c3](https://github.com/opencadc/science-platform/commit/c5863c354d8bf67c58f0e634f4791508c9d2f19d))
* **gradle:** added javadoc req. to spotless and removed yaml and misc file checking ([d458b8d](https://github.com/opencadc/science-platform/commit/d458b8d84606cee38149be8741623cc0841bc43e))
* **pre-commit:** added checks for code quality (currently disabled), leaking of secrets/passwords and errors in shell scripts ([f782245](https://github.com/opencadc/science-platform/commit/f782245c87f1dcdb697aa68942b90a4b97a4079b))
* **release-please:** removed v from tags ([fa5db36](https://github.com/opencadc/science-platform/commit/fa5db3670e6425fd6fec9a0abec2700fbef11f88))
* **security:** added egress audit for all github actions ([25e624c](https://github.com/opencadc/science-platform/commit/25e624ca9c8ed1297d5cf2e92fb5bc22e6e43b90))
* **security:** pinned all mutable github action dependencies to sha ([2a7db65](https://github.com/opencadc/science-platform/commit/2a7db657b72760ddfab1597af2317ca661aa5f48))

## [0.25.0](https://github.com/opencadc/science-platform/compare/v0.24.1...v0.25.0) (2024-11-21)


### Features

* add ability to specify registry credentials in header ([3a06b2a](https://github.com/opencadc/science-platform/commit/3a06b2af919698c588b162eecda1b8833fdc3361))
* **ci-cd:** added prod builds for platform/skaha ([1a05a47](https://github.com/opencadc/science-platform/commit/1a05a4764de340661cd5d6481d9f25e05f7ab23f))
* **container:** added build-stages for skaha based on eclipse-temurin@jdk11 and cadc-tomcat:1.3 ([3b51e5a](https://github.com/opencadc/science-platform/commit/3b51e5ab3b98d90c608cf119ac6f1241bdd5275a))
* **cosign:** added cosign verification for container image ([2c39cc1](https://github.com/opencadc/science-platform/commit/2c39cc1ab2ba3b3c83b592920e5e36e1b343461e))
* expose repository hosts through authenticated api call ([128c57a](https://github.com/opencadc/science-platform/commit/128c57a211fc09293e885f971631df5cf5e397af))
* **github-actions:** added ci for linting code ([2a52365](https://github.com/opencadc/science-platform/commit/2a52365af3fab53fa98db7875482625d229f95a4))
* **github-actions:** added testing and code coverage in ci ([4e207a5](https://github.com/opencadc/science-platform/commit/4e207a511bc89e3c34f4b12f1e434800b0a3b4b5))
* **gradle:** added doc generation plugins, added gradle.properties file to manage project settings ([ffb9e50](https://github.com/opencadc/science-platform/commit/ffb9e5088f4e6ce781f08bac1a826f0e00c0f106))
* **gradle:** added spotless linting and formatting checks for java, yaml and gradle files ([a20e7fc](https://github.com/opencadc/science-platform/commit/a20e7fc1d7595d0d6e77e658b42b38cf803646cc))
* **ossf:** added openSSF Scorecard  ([d9f5b70](https://github.com/opencadc/science-platform/commit/d9f5b702cf0f4d3716b58c625f244582b2e7a336))
* **release:** added release please trigger and build for edge builds ([704993d](https://github.com/opencadc/science-platform/commit/704993d390641bde1744ed102c025f7fa9d4a621))
* **security:** added CodeQL workflow for Java ([555014b](https://github.com/opencadc/science-platform/commit/555014b662ac7f7908958d827434d5b084958a5c))
* start of adding image registry user information ([fd427ef](https://github.com/opencadc/science-platform/commit/fd427eff5010c677dd70d68f401cc54844f57e59))


### Bug Fixes

* allow different types of private images to accommodate the ui ([aacc3c0](https://github.com/opencadc/science-platform/commit/aacc3c00fd01d5e4143afe3b7d1b6e37c275a08e))
* **build:** restricted ci to only build for x86 platforms for now since cadc-tomcat does not have arm builds ([f554886](https://github.com/opencadc/science-platform/commit/f554886498f4e46d629488fcd3bffff196860f76))
* **build:** split release version into major,minor,patch ([97b2891](https://github.com/opencadc/science-platform/commit/97b28913cb2fe18598f9b885bf95c66986c84a8c))
* **build:** updated to fix attestations to harbor ([127f7b0](https://github.com/opencadc/science-platform/commit/127f7b0110668f762063ce52cce92606f81df20e))
* code review cleanup ([60e524b](https://github.com/opencadc/science-platform/commit/60e524be0e7202fe7de6082efdbe2ea9a87882ec))
* **codecov:** updated codecov action and added verbose logging ([54ed5ff](https://github.com/opencadc/science-platform/commit/54ed5ff370361f2b83a28655b976d94c4df7b9bc))
* correct client certificate injection ([6f23434](https://github.com/opencadc/science-platform/commit/6f2343479083bc0acfaddf39ed4fb028fd0c14ab))
* **cosign:** updated to use v2.4.1 ([07b5041](https://github.com/opencadc/science-platform/commit/07b50417a4e5df046ba87b1a7c0269cde9e8e21b))
* first code pass at adding secret ([b7ff496](https://github.com/opencadc/science-platform/commit/b7ff4966812624be430bce811f18366e9a58e054))
* **gha:** added debug for release action ([71fe530](https://github.com/opencadc/science-platform/commit/71fe53099bef727513c607d6d04595c6085a36aa))
* **gha:** enabled release build ([6c8dbee](https://github.com/opencadc/science-platform/commit/6c8dbee399f1acda1f203c5424895b47abb0256d))
* **gha:** fix for release-please action ([50a755c](https://github.com/opencadc/science-platform/commit/50a755cd7dceda3024a103648872bbbe5f247cdb))
* **gha:** release action debug ([85af615](https://github.com/opencadc/science-platform/commit/85af615bb9e14b0affff46b03555752310138074))
* **gha:** release please fix for monorepo packages ([2128c32](https://github.com/opencadc/science-platform/commit/2128c32a53c35140419d86122bb187fe5335e634))
* **gha:** release verification ([4235ab5](https://github.com/opencadc/science-platform/commit/4235ab56d53f68fb73bad772a7a57a2545bd009f))
* **gha:** syntax ([45d3cf8](https://github.com/opencadc/science-platform/commit/45d3cf840b5e501b2ef2449c3a65116a6fcd03d7))
* **gha:** typo ([06388c2](https://github.com/opencadc/science-platform/commit/06388c2f6af909e4ab607e11ce5025b94a6defc8))
* **github-actions:** added default read-only permissions for codeql ([01a1ddd](https://github.com/opencadc/science-platform/commit/01a1ddd38834a4a6a2e1dea023c7249e829f631d)), closes [#723](https://github.com/opencadc/science-platform/issues/723)
* **github-actions:** changed openssf scorecard to run daily at midnight ([51a03ca](https://github.com/opencadc/science-platform/commit/51a03ca89f105a3afa841180fbbc232021f2b689))
* **github-actions:** fix for CI:Testing upload artifacts ([514670e](https://github.com/opencadc/science-platform/commit/514670e3135d07785937b09a08b2b8c3a825281c))
* **github-actions:** fix for download artifact section ([e5dc399](https://github.com/opencadc/science-platform/commit/e5dc3994233bd714bff3eed2fefff61e48fc83e4))
* **github-actions:** fix for relative path for version files ([39b38f4](https://github.com/opencadc/science-platform/commit/39b38f48bf4eab3934857c35206d2650bf78fb41))
* **github-actions:** fix for release please action config to properly edit gradle.properties file ([b5afe92](https://github.com/opencadc/science-platform/commit/b5afe92211b20d5d7c958ed1472a0966b7982a07))
* **github-actions:** updated setup-java from v2 to v4.5.0 ([9e119ac](https://github.com/opencadc/science-platform/commit/9e119ac5f264e6c72ee72077fdb6fbad078f8277))
* increase test coverage and small checks and cleanup ([6027f29](https://github.com/opencadc/science-platform/commit/6027f29ef4ccd12e2426bae5dd06d303f62e6d9e))
* many bug fixes and cleanup ([1352f6a](https://github.com/opencadc/science-platform/commit/1352f6a0292b3d1061ad888c8a150ea4519c6705))
* **opencadc.gradle:** fixed configurations needed for integration tests ([3488c58](https://github.com/opencadc/science-platform/commit/3488c58b67efa3b501f5c93f2e57ca001c994f73))
* **openSSF:** fixed the scorecard action to properly use the updated version of upload-artifact in the ci ([c67cb9a](https://github.com/opencadc/science-platform/commit/c67cb9ae889d93937b5f8051bc646b40abbc4a23))
* proper subject when injecting cert ([1fbd8cc](https://github.com/opencadc/science-platform/commit/1fbd8cc3e68f091c07722e0b23822aba659f4217))
* **release-please:** added better permissions for the workflow action, fixed path for changelog ([b26b544](https://github.com/opencadc/science-platform/commit/b26b54449f454ae3e5eb6bf065cc11853f6d4e1c))
* **release-please:** changed for root package setup ([2eca6bb](https://github.com/opencadc/science-platform/commit/2eca6bbcd9b62b2e089ec08036e7278a923f28a4))
* **release-please:** changed manifest & config files ([01f82d5](https://github.com/opencadc/science-platform/commit/01f82d5490ff16f41f7cb5ef51a0ac99b8b73e58))
* **release-please:** changed skaha to be the root package, rather than a package in the monorepo ([4dc2081](https://github.com/opencadc/science-platform/commit/4dc2081d8dca4b630c7af903593a34542bea723c))
* **release-please:** config fix for base package ([1323304](https://github.com/opencadc/science-platform/commit/13233042ef4dc58e40040b9e41e92136bd7244a5))
* **release-please:** deprecated release please config in favor of manifest only ([8369646](https://github.com/opencadc/science-platform/commit/83696467db04351e7c5310f554ad8f527f6af7bd))
* **release-please:** fix for generic release on a yaml file ([0a542ea](https://github.com/opencadc/science-platform/commit/0a542ea5950814753a09fd8ac46391f6f041746f))
* **release-please:** fix for manifest file location and edge trigger build requies release please action to succeed ([f13fdd8](https://github.com/opencadc/science-platform/commit/f13fdd8ac0f39a2ee00471826964b9334dee2376))
* **release-please:** removed test file version.yaml used for release-please testing ([a2db905](https://github.com/opencadc/science-platform/commit/a2db9054c8e6cef4b04d169e5bf0a050769c25fa))
* remove registry auth information for desktop app launching ([1162efb](https://github.com/opencadc/science-platform/commit/1162efb9fd6fbb65e5a8d510997f0286df7ab2d2))
* remove skaha image vulnerabilities ([b221f1a](https://github.com/opencadc/science-platform/commit/b221f1ac072f00db7298f45e7b95172b6b670678))
* remove unnecessary check ([d89c758](https://github.com/opencadc/science-platform/commit/d89c75896f2b3193298bc576b43b1b14e3ebf574))
* removed image vulnerability and reset version for next release ([dd480ae](https://github.com/opencadc/science-platform/commit/dd480ae1a8b377fe51eb790bbf4d64c3d5ceb0d4))
* review rework ([a84525f](https://github.com/opencadc/science-platform/commit/a84525f841a5dfdda0f567aa70a0e3147925cfb8))
* test fixes ([fd2d1a1](https://github.com/opencadc/science-platform/commit/fd2d1a121b492dd65584e3c647df808a71400669))
* use new gms library to obtain userinfo endpoint ([901cc40](https://github.com/opencadc/science-platform/commit/901cc407bae2674e19f227588f572c11f7a79667))
