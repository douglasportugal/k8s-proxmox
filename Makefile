SHELL := /bin/bash
.DEFAULT_GOAL := init

# Variables
ROOT_DIR			:= $(PWD)
TF_DIR				:= $(ROOT_DIR)/terraform
TF_VERSION			:= 1.9.8

.PHONY: init pre provisioning destroy

init: pre provisioning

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