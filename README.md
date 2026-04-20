# Arquitectura Distribuida en AWS EC2

Tres servicios independientes desplegados en instancias EC2 separadas dentro de la misma VPC.

```
EC2-1 (Frontend Angular)  →  EC2-2 (Backend Spring Boot)  →  EC2-3 (SQL Server)
       puerto 80                      puerto 8080                   puerto 1433
```

---

## Estructura del repositorio

```
proyecto-distribuido/
├── frontend/          # Angular 17 + Nginx
│   ├── src/
│   ├── nginx.conf
│   └── Dockerfile
├── backend/           # Spring Boot 3 + JPA
│   ├── src/
│   ├── pom.xml
│   └── Dockerfile
├── database/          # SQL Server 2022
│   ├── init.sql
│   ├── entrypoint.sh
│   └── Dockerfile
└── README.md
```

---

## Paso 1 — Configurar las instancias EC2

Crear 3 instancias EC2 (Amazon Linux 2023 o Ubuntu 22.04) en la misma VPC.

### Security Groups

| Instancia | Puerto | Origen              |
|-----------|--------|---------------------|
| EC2-3 DB  | 1433   | EC2-2 (IP privada)  |
| EC2-2 API | 8080   | EC2-1 (IP privada)  |
| EC2-1 Web | 80     | 0.0.0.0/0           |
| Todas     | 22     | Tu IP (SSH)         |

### Configurar UFW en cada instancia

```bash
# Crear usuario personalizado (requerido por la practica)
sudo adduser devuser
sudo usermod -aG sudo devuser

# Instalar y configurar UFW
sudo apt install ufw -y   # Ubuntu
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh

# EC2-3 (DB): solo permite backend
sudo ufw allow from IP_PRIVADA_EC2_2 to any port 1433

# EC2-2 (Backend): solo permite frontend
sudo ufw allow from IP_PRIVADA_EC2_1 to any port 8080

# EC2-1 (Frontend): acceso publico web
sudo ufw allow 80/tcp

sudo ufw enable
sudo ufw status
```

---

## Paso 2 — Instalar Docker en cada EC2

```bash
# Ubuntu
sudo apt update
sudo apt install docker.io -y
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker devuser
```

---

## Paso 3 — Desplegar EC2-3 (Base de Datos)

```bash
# Clonar repo y entrar al directorio
git clone https://github.com/tu-usuario/proyecto-distribuido.git
cd proyecto-distribuido/database

# Construir imagen
docker build -t db-sqlserver .

# Ejecutar contenedor
docker run -d \
  -p 1433:1433 \
  --name sqlserver \
  db-sqlserver

# Verificar que esta corriendo
docker ps
docker logs sqlserver
```

---

## Paso 4 — Desplegar EC2-2 (Backend)

Primero editar `backend/src/main/resources/application.properties`:
```properties
spring.datasource.url=jdbc:sqlserver://IP_PRIVADA_EC2_3:1433;databaseName=proyecto_db;encrypt=false;trustServerCertificate=true
```

```bash
cd proyecto-distribuido/backend

# Construir imagen
docker build -t backend-api .

# Ejecutar contenedor
docker run -d \
  -p 8080:8080 \
  --name backend \
  backend-api

# Verificar
docker ps
curl http://localhost:8080/health
curl http://localhost:8080/datos
```

---

## Paso 5 — Desplegar EC2-1 (Frontend)

Primero editar `frontend/src/app/app.component.ts`:
```typescript
private apiUrl = 'http://IP_PRIVADA_EC2_2:8080/datos';
```

```bash
cd proyecto-distribuido/frontend

# Construir imagen
docker build -t frontend-angular .

# Ejecutar contenedor
docker run -d \
  -p 80:80 \
  --name frontend \
  frontend-angular

# Verificar
docker ps
curl http://localhost:80
```

---

## Paso 6 — Verificar conectividad entre instancias

```bash
# Desde EC2-1, verificar conexion al backend
ping IP_PRIVADA_EC2_2
curl http://IP_PRIVADA_EC2_2:8080/health
telnet IP_PRIVADA_EC2_2 8080

# Desde EC2-2, verificar conexion a la DB
ping IP_PRIVADA_EC2_3
telnet IP_PRIVADA_EC2_3 1433
```

---

## IPs privadas (completar con las reales)

| Instancia | Rol      | IP Privada       |
|-----------|----------|------------------|
| EC2-1     | Frontend | (tu IP de EC2-1) |
| EC2-2     | Backend  | 172.31.16.114    |
| EC2-3     | Database | 172.31.29.80     |

---

## Tecnologias

- Frontend: Angular 17, Nginx
- Backend: Spring Boot 3, Java 17, JPA
- Base de datos: SQL Server 2022
- Infraestructura: AWS EC2, Docker
