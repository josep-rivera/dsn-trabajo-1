# DSN Trabajo 1 — Docker Swarm: TechRetail

Despliegue de microservicios con orquestación de contenedores para el caso de estudio TechRetail.

## Arquitectura

Clúster Docker Swarm de 3 nodos en AWS EC2 (us-east-1):

```
┌─────────────────────────────────────────────────┐
│              DOCKER SWARM CLUSTER               │
│                                                 │
│   Manager (Leader)   Worker 1     Worker 2      │
│   54.226.226.56      13.218.107.3  44.220.152.x │
│         │                │              │       │
│   ──────┴────────────────┴──────────────┴────   │
│          Red Overlay (techretail_net)            │
│   ──────┬──────────┬──────────┬──────────┬───   │
│         │          │          │          │      │
│    [frontend]  [backend]  [database]  [redis]   │
│    3 réplicas  2 réplicas  1 réplica  1 réplica │
└─────────────────────────────────────────────────┘
```

| Servicio | Imagen | Réplicas |
|---|---|---|
| frontend | nginx:alpine | 3 (escalable a 5) |
| backend | node:18-alpine | 2 |
| database | mysql:8 | 1 (manager) |
| cache | redis:7-alpine | 1 |
| visualizer | dockersamples/visualizer | 1 (manager) |

## Requisitos

- Docker Engine
- Terraform v1.10+
- AWS CLI configurado con credenciales válidas
- Key pair PEM en `aws-keys/dsn-laboratorios.pem`

## Despliegue en AWS

```bash
# 1. Provisionar infraestructura (3 EC2 + Swarm automático)
cd terraform
terraform init
terraform apply -auto-approve

# Outputs: IPs del manager, workers, URLs del frontend y visualizer
```

Terraform instala Docker, inicializa el Swarm, une los workers, crea el secret, el config y despliega el stack automáticamente.

## Comandos de verificación

```bash
# SSH al manager
ssh -i aws-keys/dsn-laboratorios.pem ec2-user@<MANAGER_IP>

# Ver nodos del clúster
sudo docker node ls

# Ver servicios y réplicas
sudo docker stack services techretail

# Ver distribución de réplicas
sudo docker service ps techretail_frontend

# Ver secrets y configs
sudo docker secret ls && sudo docker config ls

# Escalado dinámico
sudo docker service scale techretail_frontend=5

# Logs
sudo docker service logs techretail_backend
```

## Estructura del repositorio

```
├── docker-compose.yml   # Stack completo con los 5 servicios
├── nginx.conf           # Config nginx (Docker Config)
├── terraform/
│   ├── main.tf          # Provider AWS + key pair
│   ├── instances.tf     # 3 EC2 t2.micro + AMI
│   ├── security_group.tf# Puertos Swarm (2377, 7946, 4789) + HTTP
│   ├── swarm.tf         # Init Swarm + join workers + deploy stack
│   └── outputs.tf       # IPs y URLs
└── README.md
```

## Limpiar recursos AWS

```bash
cd terraform && terraform destroy -auto-approve
```

## Criterios implementados

- ✅ Clúster Swarm 1 manager + 2 workers
- ✅ 5 servicios desplegados con Docker Stack
- ✅ Red overlay `techretail_net`
- ✅ Volumen persistente para MySQL
- ✅ Frontend 3 réplicas + escalado dinámico a 5
- ✅ Backend 2 réplicas
- ✅ `restart_policy` en todos los servicios
- ✅ Docker Secrets (credenciales DB)
- ✅ Docker Configs (nginx.conf)
