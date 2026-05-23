# envoy-local

Script-driven local Envoy proxy setup for testing service mesh configs without a full cluster.

## Overview

`envoy-local` lets you spin up a local Envoy proxy instance using simple scripts and config files — no Kubernetes, no service mesh control plane required. Ideal for iterating on xDS configs, filter chains, and routing rules in isolation.

## Installation

```bash
git clone https://github.com/yourorg/envoy-local.git
cd envoy-local && go install ./...
```

## Usage

1. Write or edit a bootstrap config in `configs/`:

```yaml
# configs/simple-proxy.yaml
static_resources:
  listeners:
    - name: listener_0
      address:
        socket_address: { address: 0.0.0.0, port_value: 10000 }
```

2. Run the proxy using the wrapper:

```bash
envoy-local run --config configs/simple-proxy.yaml
```

3. Optionally watch for config changes and reload automatically:

```bash
envoy-local run --config configs/simple-proxy.yaml --watch
```

### Available Commands

| Command | Description |
|---------|-------------|
| `run` | Start a local Envoy instance with the given config |
| `validate` | Validate a bootstrap config file |
| `list` | List available config presets |

## Requirements

- Go 1.21+
- [Envoy](https://www.envoyproxy.io/docs/envoy/latest/start/install) binary available in `$PATH`

## License

MIT © [yourorg](https://github.com/yourorg)