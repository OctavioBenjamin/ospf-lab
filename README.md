# OSPF Lab con Containerlab y FRRouting

Laboratorio de enrutamiento dinámico **OSPF** desplegado como código usando **[Containerlab](https://containerlab.dev/)**, **[FRRouting (FRR)](https://frrouting.org/)** y **Alpine Linux**.

Pensado como una demostración práctica y reproducible de cómo levantar topologías de red ligeras basadas en contenedores sin necesidad de máquinas virtuales pesadas.

## Topología

![Topología del laboratorio OSPF](img/topology.png)

### Componentes

| Nodo | Rol | Imagen | Redes / IPs principales |
| :--- | :--- | :--- | :--- |
| `router-ext-1` | Router OSPF (borde) | `lab-frr:local` | `lo: 10.0.100.1/32`, `10.0.12.1/29`, `10.0.13.1/29` |
| `router-ext-2` | Router OSPF | `lab-frr:local` | `lo: 10.0.100.2/32`, `10.0.12.2/29`, `10.0.23.2/29`, `192.168.0.1/24` |
| `router-ext-3` | Router OSPF | `lab-frr:local` | `lo: 10.0.100.3/32`, `10.0.23.3/29`, `10.0.13.3/29`, `172.16.10.1/24` |
| `r3-int-1` | Router interno | `lab-frr:local` | `172.16.10.10/24`, `172.16.100.1/24` |
| `host-r2` | Host cliente | `lab-alpine:local` | `192.168.0.10/24` (GW `192.168.0.1`) |
| `servers` | Servidor | `lab-alpine:local` | `172.16.10.100/24` (GW `172.16.10.1`) |
| `hosts` | Host interno | `lab-alpine:local` | `172.16.100.25/24` (GW `172.16.100.1`) |
| `br-servers` | Bridge L2 | Linux bridge | Red de servidores (`172.16.10.0/24`) |
| `br-hosts` | Bridge L2 | Linux bridge | Red de hosts (`172.16.100.0/24`) |

## Requisitos

- Linux con **Docker**
- **[Containerlab](https://containerlab.dev/install/)**

## Puesta en marcha

### 1. Construir las imágenes locales

El `Dockerfile` multi-stage genera dos imágenes ligeras con `tcpdump` y `vim` incluidos:

```bash
docker build --target router -t lab-frr:local .
docker build --target host -t lab-alpine:local .
```

### 2. Crear los Linux bridges

```bash
sudo ip link add br-servers type bridge && sudo ip link set br-servers up
sudo ip link add br-hosts type bridge && sudo ip link set br-hosts up
```

### 3. Desplegar el laboratorio

```bash
sudo containerlab deploy -t lab.clab.yml
```

![Despliegue con Containerlab](img/containerlab-deploy.png)

## Verificación

### Vecinos OSPF y tabla de enrutamiento

```bash
docker exec -it clab-lab-ospf-router-ext-2 vtysh -c "show ip ospf neighbor"
docker exec -it clab-lab-ospf-router-ext-2 vtysh -c "show ip route"
```

![Vecinos OSPF en FRRouting](img/ospf-neighbors.png)

### Conectividad extremo a extremo

```bash
# Ping desde host-r2 hacia el servidor y el host interno
docker exec -it clab-lab-ospf-host-r2 ping -c 4 172.16.10.100
docker exec -it clab-lab-ospf-host-r2 ping -c 4 172.16.100.25

# Trazar ruta
docker exec -it clab-lab-ospf-host-r2 traceroute -n 172.16.100.25
```

### Probar convergencia OSPF

Podés simular la caída del enlace directo entre `router-ext-2` y `router-ext-3` y verificar cómo OSPF redirige el tráfico a través de `router-ext-1`:

```bash
docker exec -it clab-lab-ospf-router-ext-2 ip link set eth2 down
docker exec -it clab-lab-ospf-host-r2 traceroute -n 172.16.10.100
```

## Limpieza

```bash
sudo containerlab destroy -t lab.clab.yml --cleanup
```
