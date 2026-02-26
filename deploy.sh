#!/bin/bash

# Hetzner Cloud Terraform Deployment Script
# This script automates the Terraform workflow

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}$1${NC}"
    echo -e "${GREEN}========================================${NC}"
}

print_error() {
    echo -e "${RED}ERROR: $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}WARNING: $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    if ! command -v terraform &> /dev/null; then
        print_error "Terraform is not installed"
        echo "Install from: https://www.terraform.io/downloads.html"
        exit 1
    fi
    print_success "Terraform found: $(terraform version -json | grep terraform_version | head -1)"
    
    if ! command -v git &> /dev/null; then
        print_warning "Git is not installed (optional)"
    else
        print_success "Git found"
    fi
}

# Validate configuration
validate_config() {
    print_header "Validating Configuration"
    
    if [ ! -f "terraform.tfvars" ]; then
        print_error "terraform.tfvars not found"
        echo "Please create terraform.tfvars from terraform.tfvars.example"
        echo "Command: cp terraform.tfvars.example terraform.tfvars"
        exit 1
    fi
    
    hcloud_token=$(grep "hcloud_token" terraform.tfvars | head -1 | cut -d'"' -f2)
    if [ -z "$hcloud_token" ] || [ "$hcloud_token" = "your_hcloud_api_token_here" ]; then
        print_error "hcloud_token not set in terraform.tfvars"
        exit 1
    fi
    
    print_success "Configuration file found"
    print_success "API token configured"
}

# Initialize Terraform
init_terraform() {
    print_header "Initializing Terraform"
    terraform init
    print_success "Terraform initialized"
}

# Format files
format_files() {
    print_header "Formatting Terraform Files"
    terraform fmt -recursive
    print_success "Files formatted"
}

# Validate syntax
validate_syntax() {
    print_header "Validating Syntax"
    terraform validate
    print_success "Configuration is valid"
}

# Show plan
show_plan() {
    print_header "Terraform Plan"
    echo "This will show what resources will be created/modified/deleted"
    echo ""
    terraform plan
}

# Apply configuration
apply_config() {
    print_header "Applying Configuration"
    echo "This will create/modify/delete resources on Hetzner Cloud"
    echo -e "${YELLOW}Are you sure? (yes/no)${NC}"
    read -r response
    
    if [ "$response" != "yes" ]; then
        echo "Deployment cancelled"
        exit 0
    fi
    
    terraform apply -auto-approve
    print_success "Infrastructure deployed"
}

# Show outputs
show_outputs() {
    print_header "Deployment Outputs"
    terraform output
}

# Menu
show_menu() {
    echo ""
    echo "Hetzner Cloud Terraform Deployment"
    echo "===================================="
    echo "1. Check prerequisites"
    echo "2. Validate configuration"
    echo "3. Initialize Terraform"
    echo "4. Format files"
    echo "5. Validate syntax"
    echo "6. Show plan"
    echo "7. Apply configuration (DEPLOY)"
    echo "8. Refresh state"
    echo "9. Destroy resources"
    echo "10. Show outputs"
    echo "11. Run full setup (1-7)"
    echo "0. Exit"
    echo ""
}

# Destroy confirmation
destroy_resources() {
    print_header "DESTROY RESOURCES"
    echo -e "${RED}WARNING: This will DELETE all resources!${NC}"
    echo -e "${RED}Are you absolutely sure? (type 'destroy' to confirm)${NC}"
    read -r response
    
    if [ "$response" != "destroy" ]; then
        echo "Destroy cancelled"
        return
    fi
    
    terraform destroy
    print_success "Resources destroyed"
}

# Full setup
full_setup() {
    check_prerequisites
    validate_config
    init_terraform
    format_files
    validate_syntax
    show_plan
    apply_config
    show_outputs
    print_success "Deployment complete!"
}

# Main logic
if [ $# -eq 0 ]; then
    # Interactive menu
    while true; do
        show_menu
        read -p "Select option: " choice
        
        case $choice in
            1) check_prerequisites ;;
            2) validate_config ;;
            3) init_terraform ;;
            4) format_files ;;
            5) validate_syntax ;;
            6) show_plan ;;
            7) apply_config && show_outputs ;;
            8) print_header "Refreshing State" && terraform refresh && print_success "State refreshed" ;;
            9) destroy_resources ;;
            10) show_outputs ;;
            11) full_setup ;;
            0) echo "Exiting..." && exit 0 ;;
            *) print_error "Invalid option" ;;
        esac
    done
else
    # Command line mode
    case "$1" in
        init) check_prerequisites && validate_config && init_terraform ;;
        plan) validate_config && show_plan ;;
        apply) apply_config && show_outputs ;;
        destroy) destroy_resources ;;
        validate) validate_config && validate_syntax ;;
        output) show_outputs ;;
        setup) full_setup ;;
        *) 
            echo "Usage: $0 [init|plan|apply|destroy|validate|output|setup]"
            echo ""
            echo "Examples:"
            echo "  $0 init      - Initialize Terraform"
            echo "  $0 plan      - Show plan"
            echo "  $0 apply     - Deploy infrastructure"
            echo "  $0 destroy   - Destroy infrastructure"
            echo "  $0 validate  - Validate configuration"
            echo "  $0 output    - Show outputs"
            echo "  $0 setup     - Full automated setup"
            echo ""
            echo "Run without arguments for interactive mode"
            exit 1
            ;;
    esac
fi
