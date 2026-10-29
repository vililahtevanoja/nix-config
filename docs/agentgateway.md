# agentgateway on the Raspberry Pi

[agentgateway](https://github.com/agentgateway/agentgateway) runs side by side
with [Bifrost](bifrost.md). It calls providers directly with its own key.

- The OpenAI-compatible API listens on `127.0.0.1:4000`. The admin UI listens on
  `127.0.0.1:15000`, stats on `127.0.0.1:15020` and readiness on
  `127.0.0.1:15021`. None of these ports are opened in the firewall.
- The package is the pinned prebuilt release binary (`pkgs/agentgateway.nix`).
  It is statically linked.
- The config is generated from `hosts/raspberrypi.nix` into the Nix store. It
  has no state directory.
- Secrets are in `/var/lib/secrets/agentgateway.env` (root, 0600), which the
  service reads at start. This file is separate from Bifrost's, so the two keys
  can be rotated independently.

## First deployment

1. Create the env file on the Pi:

   ```sh
   sudo install -d -m 0700 /var/lib/secrets
   sudo install -m 0600 /dev/null /var/lib/secrets/agentgateway.env
   sudoedit /var/lib/secrets/agentgateway.env   # OPENAI_API_KEY=<key>
   ```

   Type the key in the editor; don't paste it into a shell command. The service
   fails to start while `OPENAI_API_KEY` is unset.

2. Deploy from WSL with the command in
   [Deploy changes from WSL](raspberrypi.md#deploy-changes-from-wsl). Run it
   with `build` first and then `switch`.

## Use

On the PC, keep a tunnel open:

```sh
ssh -N -L 127.0.0.1:4000:127.0.0.1:4000 -L 127.0.0.1:15000:127.0.0.1:15000 vili@raspberrypi.local
```

- Admin UI: `http://127.0.0.1:15000/ui`
- API base URL: `http://127.0.0.1:4000/v1`. Models use the same
  `openai/<model>` names as Bifrost; the prefix is stripped before the request
  goes to OpenAI.

```sh
curl http://127.0.0.1:4000/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model": "openai/gpt-4o-mini", "messages": [{"role": "user", "content": "Hello"}]}'
```

## Operate

```sh
sudo systemctl status agentgateway --no-pager
sudo journalctl -u agentgateway -n 100 --no-pager
```

- To rotate the key, `sudoedit` the env file, then
  `sudo systemctl restart agentgateway`.
- A warning at startup that MCP session IDs are not encrypted is expected. The
  config is read-only in the Nix store, so agentgateway can't write a
  generated session key to it. Only MCP uses session IDs.
- To bump the version, update `version` in `pkgs/agentgateway.nix` and the
  hash. Get the hash with:

  ```sh
  nix store prefetch-file https://github.com/agentgateway/agentgateway/releases/download/v<version>/agentgateway-linux-arm64
  ```
