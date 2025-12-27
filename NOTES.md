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
