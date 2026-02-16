# 📦 Kubernetes no Proxmox -- Provisionamento com Terraform

## 📌 Visão geral

Este projeto tem como objetivo **provisionar máquinas virtuais Ubuntu no
Proxmox VE** utilizando **Terraform**, preparando a base para a futura
implantação de um cluster Kubernetes.

Neste estágio, o escopo inclui: - Provisionamento de VMs no Proxmox -
Uso de **imagens Ubuntu Cloud** - Configuração inicial via
**Cloud-Init** - Automação do fluxo com **Makefile**

> ⚠️ **Nota:**\
> A instalação do Kubernetes **não faz parte deste repositório neste
> momento**.\
> Aqui cuidamos exclusivamente da **infraestrutura (IaaS)**.

------------------------------------------------------------------------

## 🧱 Arquitetura

    Terraform
       |
       v
    Proxmox VE
     ├─ Ubuntu VM (Cloud-Init)
     ├─ Ubuntu VM (Cloud-Init)
     └─ Ubuntu VM (Cloud-Init)

------------------------------------------------------------------------

## 🛠️ Tecnologias utilizadas

-   Proxmox VE
-   Terraform
-   Provider Proxmox
-   Cloud-Init
-   Make
-   Ubuntu Server (Cloud Image)

------------------------------------------------------------------------

## 📁 Estrutura do projeto

    .
    ├── terraform/
    │   ├── main.tf
    │   ├── provider.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── versions.tf
    │
    ├── Makefile
    └── README.md

------------------------------------------------------------------------

## ☁️ Cloud-Init

As VMs são criadas a partir de **templates Ubuntu Cloud**, com
configurações iniciais definidas via Cloud-Init, incluindo:

-   Usuário padrão
-   Chave SSH
-   Hostname
-   Atualização inicial do sistema
-   Preparação para automações futuras (Ansible / Kubernetes)

------------------------------------------------------------------------

## ⚙️ Pré-requisitos

-   Proxmox VE configurado
-   Template Ubuntu Cloud disponível
-   Terraform instalado
-   Make instalado
-   Acesso à API do Proxmox
-   Chave SSH configurada

------------------------------------------------------------------------

### Terraform

Para criar o usuário no proxmox para o terraform:

```bash
pveum role add TerraformProv -privs "Datastore.AllocateSpace Datastore.AllocateTemplate Datastore.Audit Pool.Allocate Sys.Audit Sys.Console Sys.Modify VM.Allocate VM.Audit VM.Clone VM.Config.CDROM VM.Config.Cloudinit VM.Config.CPU VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.Migrate VM.Monitor VM.PowerMgmt SDN.Use"
```
```bash
pveum user add terraform-prov@pve --password <password>
```
```bash
pveum aclmod / -user terraform-prov@pve -role TerraformProv
```

## 🔐 Variáveis sensíveis

Este projeto utiliza um arquivo `.env` para armazenar variáveis
sensíveis.\
O usuário deve criar manualmente este arquivo.

### 📄 Passo 1 -- Criar o arquivo `.env`

Crie um arquivo .env dentro da pasta do terraform chamado:

    .env

### 📄 Passo 2 -- Adicionar as variáveis

Exemplo de conteúdo:

``` bash
PROXMOX_API_URL="https://proxmox.local:8006/api2/json"
PROXMOX_API_TOKEN_ID="terraform@pve!token"
PROXMOX_API_TOKEN="SEU_TOKEN_AQUI"
```

> ⚠️ O arquivo `.env` deve estar listado no `.gitignore`.

------------------------------------------------------------------------

## 📦 Kubespray

Vamos utilizar o Kubespray(executa ansible) para provisionamento e configuração do cluster Kubernetes.

O Kubespray é um projeto oficial da comunidade Kubernetes que automatiza a criação de clusters altamente disponíveis utilizando Ansible e best practices.

🔗 Repositório oficial:
https://github.com/kubernetes-sigs/kubespray

🔐 Observações importantes

O arquivo inventory.ini não é versionado e deve ser gerado localmente

O repositório Kubespray não é apagado em execuções subsequentes do make

Caso seja necessário atualizar o Kubespray, isso deve ser feito manualmente dentro do diretório kubespray/

------------------------------------------------------------------------

## ▶️ Uso do Makefile

O Makefile abstrai os comandos Terraform mais comuns.

### Comandos disponíveis

  Comando           Descrição
  ----------------- -------------------------------
  `make init`       Inicializa o Terraform
  `make kubespray`  Realiza o clone do repo kubespray
  `make kubeconfig` Copia a arquivo admin.conf para uma pasta(kubernetes_config) 
  `make destroy`    Remove todas as VMs
  
### Fluxo recomendado

``` bash
make init
```

Para destruir tudo:

``` bash
make destroy
```
------------------------------------------------------------------------

## 🧠 Observações finais

-   Infraestrutura totalmente declarativa
-   Cloud-Init garante reprodutibilidade
-   Makefile reduz erros operacionais