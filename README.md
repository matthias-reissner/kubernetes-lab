# Kubernetes-Cluster mit Alpine Linux

Dieses Vagrant-Projekt startet einen K3s-Master (`master`) und zwei Worker
(`slave1`, `slave2`) in VirtualBox. Als Basis dient die lokale Box
`../kubernetes-cluster-alpine-linux/output/alpine-virtualbox.box`.

## Voraussetzungen

- VirtualBox und Vagrant
- Die Alpine-Box wurde im benachbarten `kubernetes-cluster-alpine-linux`-Projekt
  gebaut und liegt unter `output\alpine-virtualbox.box`.
- Internetzugang in den VMs zum Herunterladen von K3s

## Cluster starten

Im Verzeichnis dieses Projekts:

```powershell
vagrant up
```

Die VMs erhalten feste Host-only-Adressen: `192.168.56.10` (Master),
`192.168.56.11` und `192.168.56.12` (Worker). Vagrant erzeugt bei Bedarf ein
Zufallstoken in `.k3s-token` und gibt es beim Provisionieren an alle Knoten
weiter. Die Datei wird von Git ignoriert.

Clusterstatus prüfen:

```powershell
vagrant ssh master -c "sudo k3s kubectl get nodes -o wide"
```

VMs anhalten oder entfernen:

```powershell
vagrant halt
vagrant destroy
```

Die Knoten benötigen 2 GB RAM für den Master und je 1 GB für die Worker.