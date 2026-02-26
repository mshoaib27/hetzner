.PHONY: init plan apply destroy fmt validate clean help

help:
	@echo "Hetzner Cloud Terraform Commands"
	@echo "=================================="
	@echo ""
	@echo "make init     - Initialize Terraform"
	@echo "make fmt      - Format Terraform files"
	@echo "make validate - Validate configuration"
	@echo "make plan     - Show what will be created"
	@echo "make apply    - Deploy resources"
	@echo "make destroy  - Destroy all resources"
	@echo "make output   - Show outputs"
	@echo "make clean    - Remove local Terraform files"
	@echo "make refresh  - Refresh state"
	@echo ""

init:
	terraform init

fmt:
	terraform fmt -recursive

validate:
	terraform validate

plan:
	terraform plan -out=tfplan

apply:
	terraform apply tfplan

apply-force:
	terraform apply -auto-approve

destroy:
	terraform destroy

destroy-force:
	terraform destroy -auto-approve

output:
	terraform output

refresh:
	terraform refresh

clean:
	rm -rf .terraform/ terraform.tfstate* tfplan .terraform.lock.hcl

state-list:
	terraform state list

state-show:
	terraform state show

cost:
	@echo "Estimated monthly cost:"
	@echo "======================================="
	@echo "Servers (3x cx22):      ~€20.70"
	@echo "Volumes (2x 50GB):      ~€4.00"
	@echo "Load Balancer (lb11):   ~€5.00"
	@echo "Floating IPs (3):       Free"
	@echo "======================================="
	@echo "Total:                  ~€29.70/month"
	@echo ""
	@echo "Note: Prices may vary by location and currency"

.DEFAULT_GOAL := help
