apiVersion: v1
kind: Secret
metadata:
  name: keel
  namespace: keel
type: Opaque
stringData:
  BASIC_AUTH_PASSWORD: "{{ op://Personal/Keel/password }}"
