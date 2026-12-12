# Security Setup

## Secure Boot (run once after first boot)

Generate keys and sign the ESP:

    sudo sbctl create-keys
    sudo nixos-rebuild switch --flake .#Gordon
    sudo sbctl verify  # all files except kernel bzImage should be signed

Enter the BIOS with `systemctl reboot --firmware-setup`. On Gordon's MSI board, open Settings → Advanced → Windows OS Configuration → Secure Boot, set the mode to **Custom**, then under Key Management:

1. Set **Provision Factory Default keys** to **Disabled** and keep it that way. Otherwise the board restores the factory keys on the next boot.
2. Choose **Delete all Secure Boot variables**. Deleting only the PK does not stick. Answer **No** to "Reset without saving?".
3. Save with F10 and boot.

`sbctl status` must now show Setup Mode enabled. Enroll the keys, then restore the dbx, which the previous step emptied:

    sudo sbctl enroll-keys --microsoft
    sudo fwupdmgr update

Back in the BIOS, enable Secure Boot and set **Secure Boot Preset** to **Maximum Security**. The default preset boots unsigned images even with Secure Boot enabled ([FQ0001](https://github.com/Foxboron/sbctl/wiki/FQ0001)). If the machine no longer boots, disable Secure Boot and use the disk passphrase.

After the reboot, `sbctl status` must show Secure Boot enabled and Setup Mode disabled. It cannot show the preset, so check that in the BIOS again after a firmware update or reset.

## TPM2 disk unlock

PCR 0 is the firmware image. PCR 7 is the Secure Boot policy, including dbx, so a `fwupdmgr` update changes it. PCR 12 covers boot input from outside the signed image. It stays zero here, because lanzaboote embeds the cmdline in the image. PCR 11 (UKI hash) is not sealed, so a new generation still unlocks.

After a firmware, dbx or Secure Boot key change, reboot first, then reseal. Resealing before the reboot seals the old PCR values.

The volumes are `tpmLuks.devices` in `hosts/NixOS/configuration.nix`. Open them by partition label, not by kernel name:

    sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=0+7+12 /dev/disk/by-partlabel/NAME

`NAME` is each entry in that list. `systemd-cryptenroll` cannot use the already-open disk; it always asks for the passphrase. The passphrase slot stays. This file does not name disks.

If the passphrase prompt comes back, confirm the cause:

    journalctl -b -t systemd-cryptsetup | grep 'TPM policy does not match'
    systemd-analyze pcrs 0 7 12

The LUKS token does not store the old PCR values. Save the second command's output after each reseal to have something to compare with. Find out what changed before you reseal.

## SATA SSD setup — one-time provisioning

Each data disk needs one GPT partition, labeled `crypt-data1` or `crypt-data2`, formatted LUKS2. Identify the disk by serial. Set `DISK` to its `/dev/disk/by-id/` node with no partition suffix, and confirm that node is the empty disk before wiping it.

    lsblk -d -o NAME,SERIAL,SIZE,MODEL,TRAN

    DISK=/dev/disk/by-id/ata-...
    sudo sgdisk -Z "$DISK"
    sudo sgdisk -n 1:0:0 -t 1:8309 -c 1:crypt-data1 "$DISK"
    sudo udevadm settle
    sudo cryptsetup luksFormat --type luks2 --pbkdf argon2id /dev/disk/by-partlabel/crypt-data1
    sudo cryptsetup open /dev/disk/by-partlabel/crypt-data1 crypt-data1
    sudo mkfs.btrfs -L data1 /dev/mapper/crypt-data1
    sudo cryptsetup close crypt-data1

Repeat with label `crypt-data2` and filesystem label `data2`. Then enroll with the command above.

## LUKS header backups

The header holds the key slots. Back it up after the first enroll and after any reseal, and keep the files off this machine. `NAME` is each `tpmLuks.devices` entry:

    sudo cryptsetup luksHeaderBackup /dev/disk/by-partlabel/NAME --header-backup-file luks-header-NAME.bin

Restore only onto that same volume:

    sudo cryptsetup luksHeaderRestore /dev/disk/by-partlabel/NAME --header-backup-file luks-header-NAME.bin
