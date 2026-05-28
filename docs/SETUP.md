# Godot Setup

## Add-on

1. Copy `addons/makepay` into a Godot 4 project.
2. Enable `MakePay` under Project Settings -> Plugins.
3. Configure the backend URL at runtime:

```gdscript
MakePay.configure("https://your-game-backend.example")
```

## Backend

Deploy `examples/node-backend/server.js` or use it as a reference for your own
backend. Configure:

```bash
MAKEPAY_KEY_ID=
MAKEPAY_KEY_SECRET=
MAKEPAY_WEBHOOK_SECRET=
MAKEPAY_BASE_URL=https://www.makecrypto.io
```

The game must only call the backend. It must never contain MakePay merchant
secrets.

## Entitlements

After receiving a signed MakePay webhook, grant credits/items on the backend and
let the game refresh entitlements from your own game server. Do not grant paid
items only because the player returned from the browser.

