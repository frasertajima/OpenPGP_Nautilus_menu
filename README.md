# OpenPGP File Encryption for GNOME / Nautilus with YubiKey

Right-click encrypt and decrypt files directly in the Nautilus file manager using your YubiKey. No terminal required.

View workflow:

https://youtu.be/Yw19Q51dhPM

## What This Does

Adds two entries to the Nautilus right-click **Scripts** menu:

| Script | What it does | YubiKey needed? |
|--------|-------------|-----------------|
| **Encrypt** | Encrypts selected file(s) → produces `filename.ext.gpg` beside the original | **No** |
| **Decrypt** | Decrypts selected `.gpg` / `.asc` / `.pgp` file(s) → saves plaintext beside the original | **Yes** |

Multiple files can be selected and processed in one right-click.

## How It Works

GPG uses asymmetric (public-key) cryptography. The two operations are fundamentally different:

**Encrypting** only needs your **public key**, which lives in your regular keyring on disk (`~/.gnupg/`). Your YubiKey does not need to be present. The encrypted `.gpg` file can only be opened by whoever holds the matching private key — in this case, your YubiKey.

**Decrypting** requires your **private key**, which lives permanently on the YubiKey's OpenPGP applet and never leaves the card. When you decrypt, GPG delegates the private key operation to the YubiKey over USB. `pinentry-gnome3` prompts for your PIN natively in GNOME/Wayland — no terminal needed.

```
Encrypt:  file.pdf  ──[public key on disk]──►  file.pdf.gpg   (no YubiKey touch)
Decrypt:  file.pdf.gpg  ──[private key on YubiKey]──►  file.pdf   (PIN prompt appears)
```

The private key never touches your filesystem. Even if your computer is compromised, the encrypted files cannot be read without the physical YubiKey.

## Requirements

See `requirements.txt` for the full list. In short:

- GnuPG 2.x
- A YubiKey with an OpenPGP key provisioned (public key stub imported into your keyring)
- `pinentry-gnome3`
- `libnotify` (for the success/failure notification)
- GNOME Nautilus file manager

## Setup

```bash
chmod +x setup.sh
./setup.sh
```

The setup script checks your environment, copies the scripts into place, and restarts Nautilus. That's it.

## Usage

**Encrypt a file:**
1. Right-click any file in Nautilus
2. Scripts → Encrypt
3. A `filename.ext.gpg` appears beside the original — done

**Decrypt a file:**
1. Plug in your YubiKey (make sure it can encrypt/decrypt with Kleopatra or the command line)
2. Right-click a `.gpg` / `.asc` / `.pgp` file
3. Scripts → Decrypt
4. Enter your YubiKey PIN in the prompt that appears
5. The decrypted file appears beside the original

If a file with the same name already exists, the decrypted file is saved as `filename(1).ext`, `filename(2).ext`, etc.

## Scope

This workflow is for **encrypting your own files for personal use** — securing documents on your own machine. Your YubiKey is the only key that can decrypt them.

**Works with:** local drives and directly-attached external drives. Multiple files can be selected and processed in one right-click.

**Does not work with:** NAS drives browsed directly over the network (SMB/NFS/WebDAV). GPG cannot reliably write output back across a network mount. If you use a NAS, the simplest solution is to add a sync folder (e.g. Synology Drive Client) so the files are stored locally — encrypt/decrypt locally, and the sync client handles the rest.

For encrypting files to send to other people, use [Kleopatra](https://apps.kde.org/kleopatra/) which lets you select other people's public keys as recipients.

Claude Sonnet 4.6 with only minor adjustments by Fraser
