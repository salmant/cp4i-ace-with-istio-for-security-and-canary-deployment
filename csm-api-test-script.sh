echo "Set the Gateway URL."
export GATEWAY_URL=$(oc -n istio-system get route istio-ingressgateway -o jsonpath='{.spec.host}')

echo "Set the Input Parameter."
NAME=$1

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
