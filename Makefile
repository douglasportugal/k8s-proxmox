SHELL := /bin/bash
.DEFAULT_GOAL := init

# Variables
ROOT_DIR			:= $(PWD)
TF_DIR				:= $(ROOT_DIR)/terraform
KUBESPRAY_DIR		:= $(ROOT_DIR)/kubespray
TF_VERSION			:= 1.9.8
KUBESPRAY_VERSION 	:= v2.25.0

.PHONY: init pre provisioning destroy kubespray createCluster kubeconfig

init: pre provisioning kubespray createCluster kubeconfig

destroy:
	@echo "Terraform Destroy..." && \
	cd $(TF_DIR) && \
	source .env && \
	terraform destroy -auto-approve;

pre:
	@if [ ! -f /usr/local/bin/terraform ]; then \
		echo "Install tools..."; \
		echo ""; \
		echo "Download \"Terraform\" version: $(TF_VERSION)"; \
		curl -fsSL https://releases.hashicorp.com/terraform/$(TF_VERSION)/terraform_$(TF_VERSION)_linux_amd64.zip -o /tmp/tf.zip; \
		unzip -o /tmp/tf.zip -d /tmp; \
		sudo mv /tmp/terraform /usr/local/bin/; \
		rm /tmp/tf.zip; \
	else \
		echo "Terraform already installed."; \
	fi

provisioning:
	@echo "Terraform Apply..." && \
	cd $(TF_DIR) && \
	source .env && \
	terraform init -upgrade && \
	terraform apply -auto-approve

kubespray:
	@if [ -d "$(KUBESPRAY_DIR)" ]; then \
		echo "Kubespray já existe em $(KUBESPRAY_DIR), pulando clone..."; \
	else \
		echo "Clonando Kubespray..."; \
		git clone --branch $(KUBESPRAY_VERSION) https://github.com/kubernetes-sigs/kubespray.git $(KUBESPRAY_DIR); \
	fi
	@echo "Configurando inventário Kubespray..." && \
	cp -rpf $(KUBESPRAY_DIR)/inventory/sample $(KUBESPRAY_DIR)/inventory/homelab && \
	cp $(TF_DIR)/inventory.ini $(KUBESPRAY_DIR)/inventory/homelab && \
	cd $(KUBESPRAY_DIR) && \
	sed -i 's/^kube_service_addresses:/kube_service_subnets:/g' inventory/homelab/group_vars/k8s_cluster/k8s-cluster.yml && \
	sed -i 's/etcd_deployment_type: host/etcd_deployment_type: kubeadm/g' inventory/homelab/group_vars/all/etcd.yml && \
	sed -i 's/kube_network_plugin: flannel/kube_network_plugin: calico/g' inventory/homelab/group_vars/k8s_cluster/k8s-cluster.yml

createCluster:
	@echo "Create Kubernetes cluster with Kubespray..."
	@if [ ! -f "$(KUBESPRAY_DIR)/inventory/homelab/inventory.ini" ]; then \
		echo "inventory.ini não encontrado! Execute o provisionamento primeiro."; \
		exit 1; \
	fi
	@docker run --rm \
		--mount type=bind,source=$(KUBESPRAY_DIR)/inventory/homelab,dst=/inventory \
		--mount type=bind,source=$(HOME)/.ssh/id_rsa,dst=/root/.ssh/id_rsa,ro \
		--mount type=bind,source=$(HOME)/.ssh/known_hosts,dst=/root/.ssh/known_hosts,ro \
		-w /kubespray \
		quay.io/kubespray/kubespray:$(KUBESPRAY_VERSION) \
		ansible-playbook \
		-i /inventory/inventory.ini \
		--private-key /root/.ssh/id_rsa \
		-u root \
		cluster.yml -vvv

resetCluster:
	@echo "Destroy/Reset cluster kubernetes..." && \
		@echo "Create Kubernetes cluster with Kubespray..."
	@if [ ! -f "$(KUBESPRAY_DIR)/inventory/homelab/inventory.ini" ]; then \
		echo "inventory.ini não encontrado! Execute o provisionamento primeiro."; \
		exit 1; \
	fi
	@docker run --rm \
		--mount type=bind,source=$(KUBESPRAY_DIR)/inventory/homelab,dst=/inventory \
		--mount type=bind,source=$(HOME)/.ssh/id_rsa,dst=/root/.ssh/id_rsa,ro \
		--mount type=bind,source=$(HOME)/.ssh/known_hosts,dst=/root/.ssh/known_hosts,ro \
		-w /kubespray \
		quay.io/kubespray/kubespray:$(KUBESPRAY_VERSION) \
		ansible-playbook \
		-i /inventory/inventory.ini \
		--private-key /root/.ssh/id_rsa \
		-u root \
 		reset.yml -vvv

kubeconfig:
	@ansible-playbook -i $(KUBESPRAY_DIR)/inventory/homelab/inventory.ini ansible/kubeconfig.yml
