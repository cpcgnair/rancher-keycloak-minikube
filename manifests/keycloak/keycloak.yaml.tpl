apiVersion: apps/v1
kind: Deployment
metadata:
  name: keycloak
  namespace: keycloak
spec:
  replicas: 1
  selector:
    matchLabels: {app: keycloak}
  template:
    metadata:
      labels: {app: keycloak}
    spec:
      initContainers:
        - name: wait-for-postgres
          image: ${POSTGRES_IMAGE}
          command: [sh, -c, "until pg_isready -h keycloak-postgres -U ${KEYCLOAK_DB_USER} -d ${KEYCLOAK_DB_NAME}; do sleep 3; done"]
          env:
            - name: PGPASSWORD
              valueFrom: {secretKeyRef: {name: keycloak-db, key: password}}
      containers:
        - name: keycloak
          image: ${KEYCLOAK_IMAGE}
          args: [start, --http-enabled=true, --proxy-headers=xforwarded, --hostname=https://${KEYCLOAK_HOST}, --health-enabled=true]
          ports:
            - {name: http, containerPort: 8080}
            - {name: management, containerPort: 9000}
          env:
            - name: KC_BOOTSTRAP_ADMIN_USERNAME
              valueFrom: {secretKeyRef: {name: keycloak-admin, key: username}}
            - name: KC_BOOTSTRAP_ADMIN_PASSWORD
              valueFrom: {secretKeyRef: {name: keycloak-admin, key: password}}
            - {name: KC_DB, value: postgres}
            - {name: KC_DB_URL, value: jdbc:postgresql://keycloak-postgres:5432/${KEYCLOAK_DB_NAME}}
            - name: KC_DB_USERNAME
              valueFrom: {secretKeyRef: {name: keycloak-db, key: username}}
            - name: KC_DB_PASSWORD
              valueFrom: {secretKeyRef: {name: keycloak-db, key: password}}
          readinessProbe:
            httpGet: {path: /health/ready, port: management}
            initialDelaySeconds: 40
            periodSeconds: 10
            failureThreshold: 18
          resources:
            requests: {cpu: 250m, memory: 768Mi}
            limits: {cpu: "2", memory: 2Gi}
---
apiVersion: v1
kind: Service
metadata:
  name: keycloak
  namespace: keycloak
spec:
  selector: {app: keycloak}
  ports:
    - {name: http, port: 8080, targetPort: http}
---
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: keycloak-tls
  namespace: keycloak
spec:
  secretName: keycloak-tls
  commonName: ${KEYCLOAK_HOST}
  dnsNames: [${KEYCLOAK_HOST}]
  issuerRef: {name: local-selfsigned, kind: ClusterIssuer}
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: keycloak
  namespace: keycloak
  annotations:
    nginx.ingress.kubernetes.io/proxy-buffer-size: "128k"
    nginx.ingress.kubernetes.io/proxy-buffers-number: "8"
spec:
  ingressClassName: nginx
  tls:
    - hosts: [${KEYCLOAK_HOST}]
      secretName: keycloak-tls
  rules:
    - host: ${KEYCLOAK_HOST}
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: keycloak
                port: {number: 8080}
