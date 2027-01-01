Docker and Kubernetes in the sidebar, with nothing else to install: it talks to them directly.

**Docker**
- Containers grouped by Compose project, images, volumes and networks.
- Click a container: its live log, with a filter and colors.
- Start, stop, restart, run commands, see usage and details.

**Kubernetes**
- It uses your `~/.kube/config`: contexts, namespaces and identities, including AWS, Google or Azure ones if you have their program.
- Pods, deployments, services, ConfigMaps, jobs, nodes…
- Live logs, events, number of replicas and gradual restart.
- Open a manifest, change it and choose **See what would change** or **Apply to the cluster** with a right-click.

Anything that deletes or changes something asks first.
