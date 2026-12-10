# Changelog

## [0.2.0](https://github.com/opencadc/science-platform/compare/metrics-v0.1.7...metrics-v0.2.0) (2026-12-10)


### ⚠ BREAKING CHANGES

* reject non-DNS LocalQueue names; read user Metrics from LocalQueues only
* **metrics:** a configured ClusterQueue set with a repeated community label now fails Metrics startup and reads instead of summing.

### Features

* **metrics:** read each Community from exactly one ClusterQueue ([28b5445](https://github.com/opencadc/science-platform/commit/28b54459e8dfdba9323849f655a4efb4e9de234b))
* reject non-DNS LocalQueue names; read user Metrics from LocalQueues only ([3104eca](https://github.com/opencadc/science-platform/commit/3104ecaf8c0970bd87e68ca08a4bc3969ab0b1bd))


### Bug Fixes

* **metrics:** build the image on Python 3.14 ([edd927d](https://github.com/opencadc/science-platform/commit/edd927d21d81c96bc4922d347803cf0e7ca3abe7))
* **metrics:** build the image on Python 3.14 ([368d034](https://github.com/opencadc/science-platform/commit/368d034006fa6ad1019a57164cd10bb00fb26f17))
* **metrics:** give cq-fair its own community label ([fa8ec2f](https://github.com/opencadc/science-platform/commit/fa8ec2f1070ef4c3e0d97c1f820d2f1ac8b8d9fe))
* **metrics:** pin image to python 3.13-slim for wheels ([0570ffa](https://github.com/opencadc/science-platform/commit/0570ffa5704860e30a8a6606c7a56c08b52b7031))
* **skaha:** format LocalQueue labels for Spotless ([b64d6d1](https://github.com/opencadc/science-platform/commit/b64d6d14934e521eb8dd796f338a14cace61971f))

## [0.1.7](https://github.com/opencadc/science-platform/compare/metrics-v0.1.6...metrics-v0.1.7) (2026-10-01)


### Features

* **metrics:** name API objects from fullnameOverride ([aca2a9e](https://github.com/opencadc/science-platform/commit/aca2a9e58391bedb5196af1da349b9f9dc3a3fcc))

## [0.1.6](https://github.com/opencadc/science-platform/compare/metrics-v0.1.5...metrics-v0.1.6) (2026-09-25)


### Features

* CANFAR Science Platform Grafana dashboards ([#1147](https://github.com/opencadc/science-platform/issues/1147)) ([faca289](https://github.com/opencadc/science-platform/commit/faca289eb5ae3da86f0342fcaef5a282e5078c49))
* **metrics:** add cached four-surface usage API ([#1181](https://github.com/opencadc/science-platform/issues/1181)) ([8fe82b2](https://github.com/opencadc/science-platform/commit/8fe82b2b8fa48f7a1932a6117e02ae08afa14362))


### Bug Fixes

* **dashboards:** query the instruments the metrics service exports ([fe51411](https://github.com/opencadc/science-platform/commit/fe51411ef5c438eb90d874dc6170b2335cfdc9fc))
* **metrics:** fail fast on retired or placeholder settings and harden delivery ([5de97a5](https://github.com/opencadc/science-platform/commit/5de97a507d462056d2d46bd2351c1271f567fe10))
* **metrics:** floor Cache-Status ttl and keep startup log lines ([db7045c](https://github.com/opencadc/science-platform/commit/db7045ca595eae18362d3109c857be84105f477e))
* **metrics:** integrate Session efficiency over each pod's Running time ([5fa3401](https://github.com/opencadc/science-platform/commit/5fa3401843b9624e7b63f80b273a617b3f843463))
* **metrics:** log Metrics-owned failure messages ([d412562](https://github.com/opencadc/science-platform/commit/d412562a2f8e257d12ab4327ad6b34a65d7f6429))
* **metrics:** log rejected cache payloads and drop no-op except clauses ([e1b1e1e](https://github.com/opencadc/science-platform/commit/e1b1e1e2c108f37d9e9199733db4f2614b9adb28))
* **metrics:** report rejected payloads and efficiency status, pin the payload schema ([afad554](https://github.com/opencadc/science-platform/commit/afad5541557aab93940fca60a5629017dac11bea))
* **metrics:** report Session requests from active Jobs and share Kubernetes reads ([8b18d5a](https://github.com/opencadc/science-platform/commit/8b18d5ad992de550944857f0c4d094421b0fc2ab))
* **metrics:** serve two-stage snapshots through one refresher and correct Session reports ([d220810](https://github.com/opencadc/science-platform/commit/d22081071266a7a80884c280dd28a5f57640d750))
* **metrics:** skip Session efficiency for sessions without active Jobs ([8b9fd35](https://github.com/opencadc/science-platform/commit/8b9fd35ea3dea7595e4298ff97bd91bb704d9c9f))
* **metrics:** treat the kind version pin as a minimum ([ba2ac64](https://github.com/opencadc/science-platform/commit/ba2ac64a457769864f06248e52d6cf81fd10ff42))
* **skaha:** adjust build configuration ([60b5ba8](https://github.com/opencadc/science-platform/commit/60b5ba865121d1db8a9d10cb404c1ba3bb0af4f9))
* **skaha:** correct session name parameter ([6aa171d](https://github.com/opencadc/science-platform/commit/6aa171da30c4ea74a76dbc99c671f8c0adfc71b1))


### Performance Improvements

* **metrics:** read Kubernetes lists from the watch cache ([34e58cb](https://github.com/opencadc/science-platform/commit/34e58cbbe5fb189daabbe77d18eee80bc28aa518))


### Documentation

* **metrics:** align spec, glossary, ADRs, and runbooks with the code ([7ce9881](https://github.com/opencadc/science-platform/commit/7ce9881138162959f4b1347688fff61702ac0365))
* **metrics:** ignore AI adapter dirs and fix ADR/docs cleanup ([399416b](https://github.com/opencadc/science-platform/commit/399416b2b825ba3ea3190dd9d825f5843d1b6e59))
* **metrics:** list the names module in the package map ([c0d92d7](https://github.com/opencadc/science-platform/commit/c0d92d7b0acf3ddf6cde032c60c2c04003ff7f7b))
* **metrics:** retire harness and milestone plans in favor of ADRs ([9bc7d92](https://github.com/opencadc/science-platform/commit/9bc7d9296b9e598204d7b511517e642f84d7df04))
* **metrics:** retire harness and milestone plans in favor of ADRs ([0cf4955](https://github.com/opencadc/science-platform/commit/0cf49556c5364bc8f0cfd40c2859af4188120660))
* **skaha:** document session labels and drop planning scratch ([dc95b0c](https://github.com/opencadc/science-platform/commit/dc95b0c1f74c190693bc97cf6914ebfd5b3e20d1))

## [0.1.5](https://github.com/opencadc/science-platform/compare/metrics-v0.1.4...metrics-v0.1.5) (2026-05-13)


### Bug Fixes

* **metrics:** removed dependence on requiring cohort info for platform metrics ([404e118](https://github.com/opencadc/science-platform/commit/404e1186484c013ea63f4550a0e78577bd2a64e4))

## [0.1.4](https://github.com/opencadc/science-platform/compare/metrics-v0.1.3...metrics-v0.1.4) (2026-04-27)


### Features

* **metrics:** add reserved kube provider stub ([0ea0e62](https://github.com/opencadc/science-platform/commit/0ea0e62d4143b307df39843e1fbfe66fa516fa3a))
* **metrics:** add runtime, registry, and YAML settings ([d1d7e73](https://github.com/opencadc/science-platform/commit/d1d7e73ceda2f157e8c45ca203bf68e8a1ed4728))
* **metrics:** extend provider base protocol ([25b23a5](https://github.com/opencadc/science-platform/commit/25b23a5ce137aba1fd7b117ff62dfefb5dd95be5))
* **metrics:** platform route depends on MetricsRuntime ([127a9e3](https://github.com/opencadc/science-platform/commit/127a9e3f5d676cc21f5f62352d824ed995196a63))


### Bug Fixes

* **cleanup:** general cleanup to remove not implemented things and also have better naming ([56aa40f](https://github.com/opencadc/science-platform/commit/56aa40f790502b1ce2879753279eac193469cf62))


### Documentation

* **metrics:** document TTL cache backends ([b3bab8b](https://github.com/opencadc/science-platform/commit/b3bab8b219735a02d009f53362b1ab3b35258797))
* **metrics:** instantiated architecture rework ([7a18a37](https://github.com/opencadc/science-platform/commit/7a18a37dca8f11ffdb862402acd1bf9b1ac9c155))
* **metrics:** refresh architecture for M4 runtime ([90992ff](https://github.com/opencadc/science-platform/commit/90992ff1230ed1dd45dfb8b2be76f57bccf15926))
* **metrics:** refresh milestone plans and M4–M5 roadmap ([a43ce74](https://github.com/opencadc/science-platform/commit/a43ce745bbaadde7bf3f0371be15f3effe8a39ca))
* **metrics:** update milestone process ([73cc583](https://github.com/opencadc/science-platform/commit/73cc5830619a74fc3f78dd68e6560744328d94d0))

## [0.1.3](https://github.com/opencadc/science-platform/compare/metrics-v0.1.2...metrics-v0.1.3) (2026-04-24)


### Features

* **harness:** v2 ([74b48ad](https://github.com/opencadc/science-platform/commit/74b48ad3e1e9b4c7237647e68582648c52f42cfa))
* **metrics:** add Helm chart, Minikube scripts, and CI updates ([4af37e3](https://github.com/opencadc/science-platform/commit/4af37e31bc98db5df73b809bea1e9dddd930de06))
* **metrics:** implement CI/CD workflows for Metrics API, including linting, testing, and release automation ([38432e0](https://github.com/opencadc/science-platform/commit/38432e020d2081e4e43f30ea80dcc856ac7e92b4))
* **metrics:** Kueue Helm RBAC, Minikube helpers, and CI ([5b18b8d](https://github.com/opencadc/science-platform/commit/5b18b8d4718fa2544f53e0789800b3a9011f4842))
* **metrics:** Kueue platform engine and HTTP cache headers ([b5f56a5](https://github.com/opencadc/science-platform/commit/b5f56a54713f92e3bc474110e24ab9e07f61869e))
* **metrics:** M1 compose stack, prerequisites, CI and docs ([de0226d](https://github.com/opencadc/science-platform/commit/de0226ddea97b48d972a06389c06c2d2c1d47ea9))
* **metrics:** M3 layered layout and platform source settings ([b027145](https://github.com/opencadc/science-platform/commit/b027145c811fe1e85df195f0803f9f2f09c67d66))
* **metrics:** minikube smoke, Skaffold, and platform metrics cleanup ([90bb692](https://github.com/opencadc/science-platform/commit/90bb6920ff4c60fced228b7453138382040cfdab))
* **metrics:** v0.1 scafolding for the metrics service ([38b42f5](https://github.com/opencadc/science-platform/commit/38b42f55499fefe66914da3ce23c73fe46203563))


### Bug Fixes

* **build:** optimizations for docker build and improvements to ignoring non-needed files ([d905d99](https://github.com/opencadc/science-platform/commit/d905d99ff28016c4020c0b8f8e9e4b9e1ad99061))
* **build:** system ([8ec83b0](https://github.com/opencadc/science-platform/commit/8ec83b02417a3d5f1e5329be957b0f187c3c3e22))
* **ci:** bound minikube smoke waits and image loads ([754b23c](https://github.com/opencadc/science-platform/commit/754b23ca824241ef76cc31372e620d6a0bad036d))
* **cursor:** wire harness hooks to preToolUse and sync AGENTS ([85ab01f](https://github.com/opencadc/science-platform/commit/85ab01f1a18732f50084e6076fb7029e185b0493))
* **metrics:** clean kind smoke images on teardown ([c84898c](https://github.com/opencadc/science-platform/commit/c84898cde39b37b5456b29b0b6e5b778b5110e5e))
* **metrics:** improve kind smoke workflow ([873011d](https://github.com/opencadc/science-platform/commit/873011d858800720df0b6117872382a598e0516c))
* **metrics:** refine Kueue startup and cache behavior ([9936728](https://github.com/opencadc/science-platform/commit/9936728cf9435e43a1b9ddb9741143e5fa506a2d))
* **metrics:** repair release CI configuration ([cebf241](https://github.com/opencadc/science-platform/commit/cebf2414079ff1856f4a71ed21fb2dc10b85f9e3))
* **platform:** allocated now sums only status.flavorsUsage.resources[].total. It no longer adds borrowed, because Kueue total already includes borrowed quota ([8d23a77](https://github.com/opencadc/science-platform/commit/8d23a77d6b0d978bcd107f1f77ae66bd4ec8c836))
* **smoke:** use skaffold --detect-minikube=false in CI path ([d2113b9](https://github.com/opencadc/science-platform/commit/d2113b9d69308ee9c1f75cc903bddd6fb616bbd9))
* **style:** lint ([24b9cb8](https://github.com/opencadc/science-platform/commit/24b9cb8c2f116e93a1f05de092cfb4dd826af905))
* **test:** changed test setup to use kind instead of minikube ([3ee8ece](https://github.com/opencadc/science-platform/commit/3ee8ece26c8a155020caa9582f710cc4fb544c44))


### Documentation

* **agents:** updated review policy ([da05a9e](https://github.com/opencadc/science-platform/commit/da05a9e77044cecbfbd27276c1c4b14a8a6c061b))
* **metrics:** align milestone plans with roadmap review ([662e387](https://github.com/opencadc/science-platform/commit/662e387b5fd158fa0581bc32106a35e712c3bf21))
* **metrics:** Kueue runbooks, M2 outcomes, and plan updates ([3fa66c1](https://github.com/opencadc/science-platform/commit/3fa66c11d0edf55cc95a7047b9f0e534a9b42273))
* **metrics:** planning docs ([aab6adb](https://github.com/opencadc/science-platform/commit/aab6adbaf57cac6945b28bc3121b99cd9ac40556))
* **metrics:** realign M3 roadmap and environment contracts ([dba906f](https://github.com/opencadc/science-platform/commit/dba906f754a28504ec2bec747ae8039996a0323f))
* **metrics:** update AGENTS learned preferences and facts ([ef54664](https://github.com/opencadc/science-platform/commit/ef54664d81e0a57cfd8f42c31bb6130d3e2aca65))
* **plans:** updated metric plans for initial release ([fcf6956](https://github.com/opencadc/science-platform/commit/fcf6956448f9e74c88898afeebdbdc0d2ffd46b6))
* **plans:** updated project setup / delivery foundation spec ([8dffe1f](https://github.com/opencadc/science-platform/commit/8dffe1fd75e8e63000df664f282737a9b50e199f))

## [0.1.2](https://github.com/opencadc/science-platform/compare/metric-v0.1.1...metric-v0.1.2) (2026-04-24)


### Bug Fixes

* **metrics:** clean kind smoke images on teardown ([c84898c](https://github.com/opencadc/science-platform/commit/c84898cde39b37b5456b29b0b6e5b778b5110e5e))
* **metrics:** improve kind smoke workflow ([873011d](https://github.com/opencadc/science-platform/commit/873011d858800720df0b6117872382a598e0516c))
* **metrics:** repair release CI configuration ([cebf241](https://github.com/opencadc/science-platform/commit/cebf2414079ff1856f4a71ed21fb2dc10b85f9e3))
* **platform:** allocated now sums only status.flavorsUsage.resources[].total. It no longer adds borrowed, because Kueue total already includes borrowed quota ([8d23a77](https://github.com/opencadc/science-platform/commit/8d23a77d6b0d978bcd107f1f77ae66bd4ec8c836))

## [0.1.1](https://github.com/opencadc/science-platform/compare/metric-v0.1.0...metric-v0.1.1) (2026-04-24)


### Bug Fixes

* **build:** optimizations for docker build and improvements to ignoring non-needed files ([d905d99](https://github.com/opencadc/science-platform/commit/d905d99ff28016c4020c0b8f8e9e4b9e1ad99061))

## 0.1.0 (2026-04-24)


### Features

* **harness:** v2 ([74b48ad](https://github.com/opencadc/science-platform/commit/74b48ad3e1e9b4c7237647e68582648c52f42cfa))
* **metrics:** add Helm chart, Minikube scripts, and CI updates ([4af37e3](https://github.com/opencadc/science-platform/commit/4af37e31bc98db5df73b809bea1e9dddd930de06))
* **metrics:** implement CI/CD workflows for Metrics API, including linting, testing, and release automation ([38432e0](https://github.com/opencadc/science-platform/commit/38432e020d2081e4e43f30ea80dcc856ac7e92b4))
* **metrics:** Kueue Helm RBAC, Minikube helpers, and CI ([5b18b8d](https://github.com/opencadc/science-platform/commit/5b18b8d4718fa2544f53e0789800b3a9011f4842))
* **metrics:** Kueue platform engine and HTTP cache headers ([b5f56a5](https://github.com/opencadc/science-platform/commit/b5f56a54713f92e3bc474110e24ab9e07f61869e))
* **metrics:** M1 compose stack, prerequisites, CI and docs ([de0226d](https://github.com/opencadc/science-platform/commit/de0226ddea97b48d972a06389c06c2d2c1d47ea9))
* **metrics:** M3 layered layout and platform source settings ([b027145](https://github.com/opencadc/science-platform/commit/b027145c811fe1e85df195f0803f9f2f09c67d66))
* **metrics:** minikube smoke, Skaffold, and platform metrics cleanup ([90bb692](https://github.com/opencadc/science-platform/commit/90bb6920ff4c60fced228b7453138382040cfdab))
* **metrics:** v0.1 scafolding for the metrics service ([38b42f5](https://github.com/opencadc/science-platform/commit/38b42f55499fefe66914da3ce23c73fe46203563))


### Bug Fixes

* **ci:** bound minikube smoke waits and image loads ([754b23c](https://github.com/opencadc/science-platform/commit/754b23ca824241ef76cc31372e620d6a0bad036d))
* **cursor:** wire harness hooks to preToolUse and sync AGENTS ([85ab01f](https://github.com/opencadc/science-platform/commit/85ab01f1a18732f50084e6076fb7029e185b0493))
* **metrics:** refine Kueue startup and cache behavior ([9936728](https://github.com/opencadc/science-platform/commit/9936728cf9435e43a1b9ddb9741143e5fa506a2d))
* **smoke:** use skaffold --detect-minikube=false in CI path ([d2113b9](https://github.com/opencadc/science-platform/commit/d2113b9d69308ee9c1f75cc903bddd6fb616bbd9))
* **style:** lint ([24b9cb8](https://github.com/opencadc/science-platform/commit/24b9cb8c2f116e93a1f05de092cfb4dd826af905))
* **test:** changed test setup to use kind instead of minikube ([3ee8ece](https://github.com/opencadc/science-platform/commit/3ee8ece26c8a155020caa9582f710cc4fb544c44))


### Documentation

* **agents:** updated review policy ([da05a9e](https://github.com/opencadc/science-platform/commit/da05a9e77044cecbfbd27276c1c4b14a8a6c061b))
* **metrics:** align milestone plans with roadmap review ([662e387](https://github.com/opencadc/science-platform/commit/662e387b5fd158fa0581bc32106a35e712c3bf21))
* **metrics:** Kueue runbooks, M2 outcomes, and plan updates ([3fa66c1](https://github.com/opencadc/science-platform/commit/3fa66c11d0edf55cc95a7047b9f0e534a9b42273))
* **metrics:** planning docs ([aab6adb](https://github.com/opencadc/science-platform/commit/aab6adbaf57cac6945b28bc3121b99cd9ac40556))
* **metrics:** realign M3 roadmap and environment contracts ([dba906f](https://github.com/opencadc/science-platform/commit/dba906f754a28504ec2bec747ae8039996a0323f))
* **metrics:** update AGENTS learned preferences and facts ([ef54664](https://github.com/opencadc/science-platform/commit/ef54664d81e0a57cfd8f42c31bb6130d3e2aca65))
* **plans:** updated metric plans for initial release ([fcf6956](https://github.com/opencadc/science-platform/commit/fcf6956448f9e74c88898afeebdbdc0d2ffd46b6))
* **plans:** updated project setup / delivery foundation spec ([8dffe1f](https://github.com/opencadc/science-platform/commit/8dffe1fd75e8e63000df664f282737a9b50e199f))
