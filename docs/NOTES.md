### Local Docker registry
Docker provides a registry image
```bash
docker run -d -p 12345:5000 --name registry --restart=always registry:latest
```
To push to this registry
```bash
docker push localhost:12345/my-image:my-tag
```
To check images available in this registry
```bash
curl http://localhost:12345/v2/_catalog
```

### PersistentVolumeClaim stuck deleting
```bash
kubectl patch pvc mypvc -p '{"metadata":{"finalizers":null}}'
```

### Namespace stuck deleting
```bash
kubectl proxy & \
  kubectl get namespace $NAMESPACE -o json | jq '.spec = {"finalizers":[]}' > temp.json
curl -k -H "Content-Type: application/json" -X PUT --data-binary @temp.json 127.0.0.1:8001/api/v1/namespaces/$NAMESPACE/finalize
```

```bash
kubectl -n <NAMESPACE> get $(kubectl api-resources --namespaced=true --no-headers -o name | egrep -v 'events|nodes' | paste -s -d, - ) --no-headers
```
