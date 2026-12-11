# k8s

yaml files for my homelab k8s instance.

## New Computer

1. Install `helm` and `helmfile`
1. Install `helm-diff`: https://github.com/databus23/helm-diff#install

## Helmfile Tips

When setting up a new cluster:

1. `cd bootstrap`
1. `helmfile diff` - review changes
1. `helmfile apply`

To remove `helmfile` controlled things:

1. Add `installed: false` to `helmfile.yaml`
1. Review `helmfile diff`
1. Run `helmfile apply`
1. Remove the entry that `installed: false` was added to

## Applying Files

Any yaml files with sensitive information contain
1Password references. To apply them to the cluster:

    cat cloudflare/tunnel-token.yaml.tpl | op inject | kubectl apply -f -

## Exposing Services

Services are exposed via a cloudflared tunnel.
Once the service is stood up, some manual configuration
in cloudflare is necessary.

1. Visit [Cloudflare](https://cloudflare.com) and sign in
1. Visit Sign in > Zero Trust > Networks > Tunnels > Edit
1. Add the url to the service:
   `<service-name>.<namespace-name>.svc.cluster.local:<service-port>`

## Automated App Deploys (Keel)

Keel watches the self-published `:latest` images and rolls out their Deployments
when the image digest behind the tag changes. Polling runs every 2 minutes, so
`docker push` is enough; no webhook from GitHub is required.

Enrolled Deployments carry these annotations:

    keel.sh/policy: force
    keel.sh/matchTag: "true"
    keel.sh/trigger: poll
    keel.sh/pollSchedule: "@every 2m"

Keel is installed from `keel/`:

    cd keel && helmfile diff && helmfile apply

The admin password lives in `op://Personal/Keel/password` and is applied
separately, after the namespace exists:

    kubectl create namespace keel
    cat keel/secret.yaml.tpl | op inject | kubectl apply -f -

The UI and API are tailnet-only at https://keel.internal.luckywatcher.dev
(basic auth, user `admin`). Trigger an immediate deploy:

    curl -u "admin:$(op read op://Personal/Keel/password)" \
      -X POST https://keel.internal.luckywatcher.dev/v1/webhooks/native \
      -d '{"name":"ghcr.io/brian-petersen/snow","tag":"latest"}'

Note that `snow` and `snow-public` share the same image, so triggering a deploy
for that image restarts both Deployments.

## Other Tips

- [Grafana Dashboards](https://grafana.com/grafana/dashboards/) -
  ids can be grabbed and added to
  `./monitoring/datasources-and-dashboards.yaml`
    - If the dashboard doesn't load,
    sometimes a datasources var has to be specified
- [Prometheus Helm Charts](https://github.com/prometheus-community/helm-charts/tree/main/charts) -
  additional services can be scraped if added
  - Think Redis, Erlang, etc.
