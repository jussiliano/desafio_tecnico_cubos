Desafio Técnico DevOps — Infra Local com Terraform + Docker + Observabilidade

Este repositório entrega um ambiente 100% local (sem dependência de cloud paga) construído com Infraestrutura como Código (Terraform) orquestrando containers Docker. O ambiente implementa separação de rede externa e rede interna, proxy reverso, persistência de dados, variáveis de ambiente para credenciais, e inclui um stack opcional de observabilidade (Grafana + Prometheus) também via Terraform.

Objetivo

Disponibilizar ao usuário uma página frontend acessível via browser, que se comunica com um backend pela rota /api através de um proxy reverso. O backend, por sua vez, acessa um banco PostgreSQL 15.8 em rede interna. O ambiente é replicável com poucos comandos e reinicia automaticamente em caso de parada dos containers.

Arquitetura
Componentes

Reverse Proxy (Nginx): único ponto de entrada exposto ao host, roteia:

/ → Frontend

/api e /api/ → Backend

Frontend: aplicação estática (HTML/JS) acessível ao usuário

Backend (Node.js): inacessível diretamente ao usuário, acessado somente via proxy

PostgreSQL 15.8: inicializa com script SQL fornecido e persiste dados em volume

Observabilidade (opcional, mas incluída):

Grafana (exposto)

Prometheus (interno)

cAdvisor (métricas de containers)

node-exporter (métricas do host)

Redes

Rede externa (public): utilizada apenas pelo proxy, que expõe a porta ao host

Rede interna (private, internal=true): utilizada por proxy + frontend + backend + db

Backend e DB não expõem portas ao host

Rede de monitoramento (monitoring, internal=true): utilizada por Grafana/Prometheus/exporters

Apenas Grafana expõe porta ao host

Fluxo de requisições

Usuário acessa: http://localhost:8080

Proxy encaminha:

/ → frontend

/api e /api/ → backend

Backend acessa db via rede interna privada


Requisitos atendidos

 Execução local (sem recursos pagos de nuvem)

 Serviços e banco em contêineres Docker

 Imagens Docker para frontend e backend

 Terraform orquestrando containers, redes e volumes

 Redes interna e externa com isolamento

 Backend inacessível diretamente ao usuário

 Acesso ao banco via variáveis de ambiente

 PostgreSQL 15.8 com script SQL de inicialização

 Persistência com volume

 Reinício automático dos containers (unless-stopped)

 Observabilidade com Grafana exposto e Prometheus interno

Pré-requisitos

Docker Engine instalado e funcionando

Terraform instalado (>= 1.5 recomendado)

Estrutura do repositório

Os nomes abaixo refletem a organização típica utilizada. Ajuste se seu repo tiver diferenças.

infra/                    # Terraform (orquestra containers, redes, volumes)
proxy/                    # Nginx reverse proxy
frontend/                 # Frontend estático (Dockerfile com Nginx)
backend/                  # Backend Node.js
db/                       # init.sql do PostgreSQL
observability/            # Prometheus + provisionamento do Grafana (datasource/dashboards)


Subir a aplicação (infra principal)

Entre na pasta de infraestrutura:

cd infra

Inicialize:

terraform init
terraform apply -auto-approve

Acesse no navegador:

Aplicação: http://localhost:8080

Derrubar a aplicação

cd infra
terraform destroy -auto-approve

