# Cloth Bank on AWS (these resources cost money while running)
Run locally first: `docker compose up --build`, open http://localhost:8080

Repos: push this folder as `cloth-bank`, and the contents of `cloth-bank/` as `cloth-bank-gitops`.

1. `aws s3 mb s3://YOUR-BUCKET --region us-east-2`
2. In `terraform/`: `terraform init -backend-config="bucket=YOUR-BUCKET"` then `terraform apply -var="my_ip_cidr=YOUR.IP/32"` (creates VPC, EKS, ECR, RDS)
3. `aws eks update-kubeconfig --region us-east-2 --name clothbank-eks`
4. Put the `db_host` output in `configmaps.yml` in the gitops repo.
5. Admin password: AWS console, Secrets Manager (`db_secret_arn` output).
6. Create the tables (Linux or Git Bash):
   `kubectl run dbinit --rm -i --restart=Never --image=mysql:8.4 --env=MYSQL_PWD='RDS_PASSWORD' -- mysql -h DB_HOST -u admin < database/init.sql`
7. Create the app user:
   `echo "CREATE USER 'app'@'%' IDENTIFIED BY 'APP_PASSWORD'; GRANT SELECT,INSERT,DELETE ON clothbank.* TO 'app'@'%';" | kubectl run dbuser --rm -i --restart=Never --image=mysql:8.4 --env=MYSQL_PWD='RDS_PASSWORD' -- mysql -h DB_HOST -u admin`
8. `kubectl create secret generic cloth-secret --from-literal=DB_USER=app --from-literal=DB_PASSWORD='APP_PASSWORD' --from-literal=ADMIN_PASSWORD='ADMIN_LOGIN_PASSWORD'`
9. In `Jenkinsfile` set your account ID, then run it. Jenkins needs Docker, AWS CLI, Trivy, SonarScanner, a SonarQube server named `sonar` with webhook, and a `github-creds` credential.
10. Install Argo CD and sync `cloth-bank-gitops` (path `.`, namespace `default`).
11. `kubectl get svc cloth-app`

Error 500 or "Could not save": `kubectl logs deploy/cloth-app`
Cleanup: delete the Argo CD app with cascade, then `terraform destroy -var="my_ip_cidr=YOUR.IP/32"`.
