# Alpine Linux Vagrant Box (VirtualBox)

Dieses Projekt baut eine eigene Vagrant-Box direkt aus dem offiziellen Alpine-Linux-ISO. Es verwendet keine fertige Drittanbieter-Box. Als Basis dient das kleine, fuer virtuelle Maschinen optimierte Alpine-Image `alpine-virt` fuer x86_64.

## Voraussetzungen

- Windows 10/11 (64 Bit)
- Oracle VirtualBox, installiert unter `%ProgramFiles%\Oracle\VirtualBox`
- HashiCorp Vagrant und Packer, beide ueber `PATH` erreichbar
- Windows OpenSSH Client (`ssh-keygen`)
- Internetverbindung fuer Alpine-ISO, Release-Pruefsumme und Packer-Plugin

## Box bauen

Im Projektverzeichnis eine Eingabeaufforderung oeffnen und ausfuehren:

```bat
create-box.bat
```

Das Skript erledigt die Build-Schritte:

1. Prueft, ob Packer, Vagrant und VirtualBox verfuegbar sind.
2. Liest Alpines aktuelles Release-Metadatum und waehlt das `alpine-virt`-ISO. Die SHA-256-Pruefsumme wird an Packer uebergeben und beim Download verifiziert.
3. Erzeugt einen temporaeren SSH-Schluessel fuer den Packer-Build und entfernt ihn nach dem Build wieder.
4. Initialisiert das Packer-VirtualBox-Plugin, validiert die Konfiguration und installiert Alpine unbeaufsichtigt auf einer 2-GB-Systemplatte.
5. Richtet den `vagrant`-Benutzer sowie SSH ein, installiert VirtualBox Guest Additions und sudo und verpackt die VM als Box.
6. Registriert die Box lokal als `alpine-virtualbox`.

Die VM wird mit 1 CPU, 512 MB RAM und einer dynamisch belegten Platte gebaut. Die fertige Box liegt unter `output\alpine-virtualbox.box`. Der erste Build kann wegen ISO- und Plugin-Download laenger dauern; folgende Builds verwenden den Packer-Cache.

## Box starten

Nach erfolgreichem Build:

```bat
vagrant up --provider virtualbox
vagrant ssh
```

Die lokale [Vagrantfile](./Vagrantfile) konfiguriert die VM mit 1 CPU und 512 MB RAM, verwendet Alpines `/bin/ash` als SSH-Shell und laesst Vagrant die SSH-Schluessel-Authentifizierung verwalten. Zum Beenden:

```bat
vagrant halt
```

## Build-Konfiguration

- [`packer\alpine.pkr.hcl`](./packer/alpine.pkr.hcl): VirtualBox-ISO-Build und Vagrant-Paketierung.
- [`packer\http\answers`](./packer/http/answers): Unbeaufsichtigte Alpine-Installation.
- [`packer\provision.sh`](./packer/provision.sh): Guest Additions, sudo und Box-Bereinigung.
- [`build-box.ps1`](./build-box.ps1): Ermittelt das aktuelle ISO samt SHA-256 und fuehrt den Packer-Build mit einem temporaeren SSH-Schluessel aus.
- [`create-box.bat`](./create-box.bat): Prueft Voraussetzungen, startet den Build und registriert die fertige Box lokal.

Der vorinstallierte Benutzer lautet `vagrant` (Passwort fuer lokale Konsolenanmeldung: `vagrant`); Vagrant verwendet SSH-Schluessel, sudo ist passwortlos. Diese Zugangsdaten sind ausschliesslich fuer lokale Entwicklungs- und Test-VMs gedacht und sollten nicht fuer produktive Systeme verwendet werden.
