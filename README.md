# Istio

Istio is an open service mesh platform which provides a uniform way to connect, manage and secure microservices. 
Istio allows us to add capabilities of security, observability and traffic management to our applications without having to write codes for security and networking from scratch. 
The Istio Service Mesh secures interactions within the communication network by providing mutual Transport Layer Security (mTLS). 
This layer acts as a perfect solution to authenticate services, enforce security and compliance policies, and encrypt the traffic flow between services. 
To increase security and compliance across your environment, the components deployed in the Istio Service Mesh by default are not exposed outside the cluster. 
An application deployed in the Istio Service Mesh will be exposed to the external world through the Istio Ingress Gateway. 

In a service mesh, requests between services are routed through the `Envoy` proxy which runs as a sidecar within each pod. 
Through these proxies, a service mesh is able to control every aspect of communications. 
In other words, Istio works by deploying the `Envoy` sidecar proxy to every microservice. 

As a common practice within software deployments, Istio can also be used to support safe upgrades through canary rollouts and A/B testing. 
The idea behind canary deployment is to introduce a new version of a service by first testing it using usually a small percentage of user traffic, and then if all goes well, we increase the percentage to gradually phase out the old version. 

Istio also provides observability for your service mesh. It helps to understand the structure and health of the service mesh by monitoring traffic flow to automatically infer the topology and report errors. It visualises the service mesh topology and provides visibility into features like request routing, request rates, latency and more. 


## Security and Traffic Management by Istio for IBM App Connect Enterprise

IBM Cloud Pak for Integration (CP4I) bundles different integration products, including IBM App Connect Enterprise (ACE). 
In this demo, we examine how to use IBM ACE together with the Red Hat OpenShift Service Mesh (OSSM). 
Our experiment in this repo shows how to use Istio to enable Canary deployment or A/B testing when rolling out a new version of the ACE integration safely and securely. 
Canary deployment is a typical use case for the Istio service mesh, and it is about routing traffic to a new version of a deployment without taking the original version offline. 
Firstly, we deploy two different versions of the ACE integration server. 
Then, we use Istio to secure our applications and distribute the traffic load among different versions of our App Connect integrations. 
This practical experiment shows how Istio Service Mesh can facilitate A/B testing or Canary deployment and help track the user impact of changes. 
The Canary release, which provides a newer version, will be rolled out to a smaller group of users initially to minimise risk and detect problems. 
If there is a problem with the newer version of the integration, only a small percentage of users are affected, and the change can either be fixed or quickly reverted. 
We use the Istio's observability console called Kiali to observe what microservices in the Istio Service Mesh are doing, validate the Istio configuration, and see any issues. 


## Architectural View

IBM App Connect Enterprise (ACE) is a component within IBM Cloud Pak for Integration (CP4I). 
This repo provides a comprehensive guide on how to integrate ACE and OpenShift Service Mesh (OSSM) in Cloud Pak for Integration (CP4I). 
For our experiment, two different versions of ACE integration servers are deployed in the `ace-dev` namespace on our OpenShift cluster. 
The ACE servers are named `csm-api-v1` and `csm-api-v2` respectively. 
Istio Ingress Gateway is the component, which operates at the edge of the mesh and it serves as a traffic controller for incoming requests. 
Istio Gateway is used to make the ACE applications accessible from outside of the cluster. 
Any traffic to or from outside of the mesh is not permitted by default. 
Istio uses Gateways to manage inbound and outbound traffic from the mesh. 
A Virtual Service is used to configure routing to the backend services. 
Traffic splitting weights can be also determined in the Virtual Service. 
In our demo, 80% of requests go to `csm-api-v1` and 20% of requests go to `csm-api-v2`. 
With Istio, the mutual TLS (mTLS) is automatically enforced as well. 
Sidecar Proxy is a separate container that runs alongside the application container in a pod. 
The architectural view is shown in the following figure. 

![architectural_view_ace_istio](images/architectural_view_ace_istio.png)


## OpenShift Environment

In our OpenShift cluster, the main namespaces are `openshift-operators`, `istio-system`, `cp4i-dev`, and `ace-dev`. 
Operators are deployed in the `openshift-operators` project. 
These operators installed are available in all namespaces. 
They are `IBM Cloud Pak for Integration`, `Apache CouchDB`, `IBM App Connect`, `IBM Cloud Pak for Integration Operations Dashboard`, `Red Hat OpenShift Service Mesh`, `Red Hat OpenShift Distributed Tracing Platform` and `Kiali`. 
The Platform Navigator is created in the `cp4i-dev` project. 
The Platform Navigator is a user interface for the IBM CP4I that allows us to deploy and manage instances of the integration capabilities from a central location. 
The `istio-system` project is the namespace where we create SMCP (Service Mesh Control Plane) and SMMR (Service Mesh Member Roll) in which the `ace-dev` namespace is added to the members. 
In general, all the namespaces listed in SMMR will be Istio enabled. 
In other words, to enroll the `ace-dev` project into the service mesh, it has to be added as a member of SMMR. 
The Integration Design (Designer Authoring) instance and the Integration Runtime (Dashboard) instance are created into the `ace-dev` project. 
The reason is that we would like to deploy the ACE integration servers in the `ace-dev` project. 
In this project, Istio resources such as `Gateway`, `Virtual Service` and `Destination Rules` are required to access the ACE deployments, explained in the next sections. 
The OpenShift projects created in the cluster are structured as follows: 

```
.
+-- openshift-operators
¦   +-- Installed Operators
¦       +-- IBM Cloud Pak for Integration (All Namespaces)
¦       +-- Apache CouchDB (All Namespaces)
¦       +-- IBM App Connect (All Namespaces)
¦       +-- IBM Cloud Pak for Integration Operations Dashboard (All Namespaces)
¦       +-- Red Hat OpenShift Service Mesh (All Namespaces)
¦       +-- Red Hat OpenShift Distributed Tracing Platform (All Namespaces)
¦       +-- Kiali (All Namespaces)
+-- istio-system
¦   +-- Installed Operators
¦       +-- Red Hat OpenShift Service Mesh (All Namespaces)
¦       ¦   +-- Istio Service Mesh Control Plane (basic)
¦       ¦   +-- Istio Service Mesh Member Roll (default with the "ace-dev" member)
¦       +-- ...
+-- cp4i-dev
¦   +-- Installed Operators
¦       +-- IBM Cloud Pak for Integration (All Namespaces)
¦       ¦   +-- Platform UI (Platform Navigator)
¦       +-- ...
+-- ace-dev
¦   +-- Installed Operators
¦   ¦   +-- IBM App Connect (All Namespaces)
¦   ¦   ¦   +-- Integration Design (Designer Authoring)
¦   ¦   ¦   +-- Integration Runtime (Integration Dashboard)
¦   ¦   ¦   +-- Integration Servers
¦   ¦   ¦       +-- csm-api-v1
¦   ¦   ¦       +-- csm-api-v2
¦   ¦   +-- ...
¦   +-- Istio Resources
¦       +-- Gateway
¦       ¦   +-- csm-api-gateway
¦       +-- Virtual Service
¦       ¦   +-- csm-api-virtualservice
¦       +-- Destination Rule
¦           +-- csm-api-v1-destinationrule
¦           +-- csm-api-v2-destinationrule
```

## Integration Flows

Two BAR files used to deploy two different versions of ACE integration flows are uploaded in the `run-time-flow-assets` folder. 
Istio will split requests across two versions of the ACE servers. 
Here we named these two ACE servers as `csm-api-v1` and `csm-api-v2`. 
You can choose whatever name you want. 
When you deploy the ACE integration servers, the following important points should be considered: 

* The `ace-dev` namespace should be added as a member of the Istio Service Mesh Member Roll (SMMR). The SMMR lists the projects which belong to the Service Mesh Control Plane. Only namespaces listed in the SMMR are affected by the control plane. The `ace-dev` project does not belong to the service mesh until you add it to the member roll. Therefore, the namespace called `ace-dev` where the ACE integration servers are going to be deployed needs to be listed in the members of SMMR in the `istio-system` project. 

![service_mesh_member_roll](images/service_mesh_member_roll.png)

* The `sidecar.istio.io/inject: 'true'` annotation needs to be added to the ACE deployment advanced metadata for the automatic injection of the `Envoy` sidecar proxy. Basically, to deploy an application into the Service Mesh, you must specify this annotation. It instructs Istio to automatically inject `Envoy` sidecar proxies when we deploy the ACE server on our OpenShift cluster. Therefore, an `Envoy` sidecar proxy container is automatically injected by Istio in each ACE pod, as shown in the following figure.

![istio_proxy_container_in_ace_pod](images/istio_proxy_container_in_ace_pod.png)

* You need to also disable creating external Routes. This is because any direct access to Kubernetes Services associated with the ACE deployments should not be allowed. The ACE deployments should be exposed only through Istio Gateways. 

![ace_deployment_advanced_metadata](images/ace_deployment_advanced_metadata.png)

This is the reason why if you try to call the ACE service in the Integration Dashboard, an error will be sent back. 
Because the ACE service is exposed only via the Istio Ingress Gateway. 

![400_bad_request_error_integration_dashboard](images/400_bad_request_error_integration_dashboard.png)


## Istio Resources

In order to expose the deployed ACE services, additional Istio resources have to be created in the `ace-dev` namespace where the ACE servers are deployed. 
One `Gateway`, one `Virtual Service` and two `Destination Rules`. 
The YAML files used to create these Istio resources are uploaded in the `istio-resources` folder. 

You need to make sure you put a correct URI prefix in the Virtual Service YAML file (`csm-api-virtualservice.yaml`) based on the ACE designs. 
In this way, Istio redirects any request with the defined prefix to the ACE services in the backend. 
The URI prefix in our demo is defined as `/csmAPI/csm`. 
Traffic splitting is accomplished in Istio by adjusting traffic weights determined in an Istio Virtual Service. 
For our experiemnt, 80% of the traffic will be sent to the first version of the ACE instance and 20% to the second version of the ACE instance. 
Moreover, the `host` fields in destination should include the name of Kubernetes Services created in the `ace-dev` namespace for the associated ACE deployments. 
In order to find the name of Kubernetes Services, in the OpenShift console you need to firstly choose the `ace-dev` project and ahterwards go to `Networking` and then `Services`. 
It looks like `<ACE deployment name>-is`. 
The `csm-api-v1-is` Kubernetes Service for the first ACE deployment (`csm-api-v1`) and the `csm-api-v2-is` Kubernetes Service for the second ACE deployment (`csm-api-v2`), respectively. Similarly, the name of Kubernetes Services should be included in the `host` fields of the Destination Rule files (`csm-api-v1-destinationrule.yaml` and `csm-api-v2-destinationrule.yaml`) created for two versions of ACE deployments. 
Destination Rules specify where the traffic should be routed once the routing rules (e.g. prefix) are met. 
It is worth mentioning that one different Destination Rule should be created for each version of the ACE server deployed. 


## Test Script

Once all the Istio resources (`Gateway`, `Virtual Service` and `Destination Rules`) have been created in the `ace-dev` project, both ACE servers are accessible by the Istio Gateway. 
Now we need to confirm the ACE service is accessible from outside the cluster. 
To this end, we make sure that the Istio Gateway and Virtual Service are set correctly and the ACE service is reachable from the Istio Gateway. 
The test script below can be applied to observe how traffic is distributed among the two versions of the ACE servers according to the policies defined in the Istio Virtual Service. 

```
echo "Set the Gateway URL."
export GATEWAY_URL=$(oc -n istio-system get route istio-ingressgateway -o jsonpath='{.spec.host}')

echo "Set the Input Parameter."
NAME="John"

echo "Set the URI Prefix."
PREFIX="csmAPI/csm"

echo "Call the API exposed by Istio."
for i in {1..10}; do \
curl http://$GATEWAY_URL/$PREFIX/$NAME \
   -H 'X-CANARY: TEST' \
   -H 'Content-Type: application/json' \
   -H 'Accept: application/json'; \
echo;
done
```

According to the weights assigned to each integration deployment, almost 80% of the requests are directed to the first ACE service and 20% to the second ACE service as expected. As shown in the following output, `Welcome to the IBM Customer Success Community!` is returned by the first ACE service and `Welcome to the IBM Customer Success Team!` is returned by the second ACE service. 

![ace_test_script](images/ace_test_script.png)


## Istio's Kiali Web UI

The Kiali dashboard shows the structure and the complete health of our service mesh by displaying the topology and traffic flow. 
To open up the Kiali dashboard, you need to find the `Location` (URL) of the `Kiali` Route in the `istio-system` project. 
The application graph shown by Kiali implies that all of the ACE deployments integrate successfully with the Istio Service Mesh. 
As shown in the following figure, service calls are directed from the Istio Ingress Gateway and distributed across the two ACE server versions. 
Importantly, the lock icons on the edges indicate mutual TLS (mTLS) communications. 
Kiali confirms the workloads only communicate using mTLS securely as they are migrated to Istio. 

![kiali_ace_dev](images/kiali_ace_dev.png)


## Red Hat OpenShift Service Mesh (OSSM)

https://www.redhat.com/en/technologies/cloud-computing/openshift/what-is-openshift-service-mesh


## Contact

If you have any question, please send an email to `Salman.Taherizadeh@gmail.com`. 
 

