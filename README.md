NotesApp - Kubernetes Deployment Automation

Ce projet automatise le déploiement d'une application web 3-tiers (Frontend, Backend, Database) sur un cluster Kubernetes local en utilisant Ansible et Terraform.

📋 Prérequis

Une machine Ubuntu (VM ou Physique)

Accès Internet

Droits Sudo

🚀 Installation Rapide

Cloner le dépôt :

git clone [https://github.com/votre-user/votre-repo.git](https://github.com/votre-user/votre-repo.git)
cd votre-repo


Installer Ansible :

sudo apt update
sudo apt install ansible -y


Lancer le déploiement :

ansible-playbook site.yaml --ask-become-pass


Accéder à l'application :
À la fin de l'exécution, le lien s'affichera dans le terminal (ex: http://notes.192.168.49.2.nip.io)

🛠 Technologies

App : Python Flask, HTML/JS, PostgreSQL

Infra : Docker, Minikube, MetalLB, NGINX Ingress

Automation : Ansible, Terraform

📂 Structure

/ansible : Le playbook principal (site.yaml)

/terraform : Les fichiers de définition d'infrastructure (.tf)

/backend : Code source de l'API

/frontend : Code source du site web
