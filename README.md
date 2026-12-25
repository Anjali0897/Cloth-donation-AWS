# 👕 Cloth Bank – PHP + MySQL on AWS

Cloth Bank is a clothes donation web app (PHP/CSS front end + MySQL database).
It is deployed on AWS:

`User → Application Load Balancer → EC2 Auto Scaling group → Amazon RDS (MySQL)`

## 📁 Repository structure

```
cloth-bank/
├── database/             # MySQL schema (init.sql)
├── images/               # Screenshots
├── bmi/  caloriecalculator/  weightconverter/  maps/
├── public/
├── config.php            # Database connection
├── index.php             # Home page
├── signup.php            # Volunteer sign up
├── donate-cloth.php      # Donation form
├── find-donor.php        # Donor list
├── search.php            # Search by area
├── indexadmin.php        # Admin login
├── deletedata.php        # Admin delete
├── *.html, *.css         # Facts, chart and styles
└── README.md
```

## 🧰 Tech stack

| Purpose | Tool |
|---|---|
| Application | PHP, HTML, CSS |
| Database | Amazon RDS for MySQL 8.4 |
| Compute | Amazon EC2 (t3.micro), Auto Scaling group |
| Load balancing | Application Load Balancer |
| Network | VPC, Internet Gateway, NAT gateway, security groups |
| Region | `us-east-2` |

## ✅ Prerequisites

- AWS account with VPC, EC2, ELB and RDS permissions
- MySQL client on the machine used to create the tables
- Git installed locally

---

## Step 1 – Create the network

1. Create VPC `cloth-vpc` (`10.0.0.0/22`).
2. Create public subnets `pub-sub-1` and `pub-sub-2`, private subnets `prv-sub-1` to `prv-sub-3`, and database subnets `RDS-Pvt-subnet-1` and `RDS-Pvt-subnet-2`.
3. Attach `My-IGW` and create `My-NAT` in a public subnet.
4. Route `0.0.0.0/0` to the Internet Gateway in `my-pub-route`, and to the NAT gateway in `my-prv-route`.

![VPC resource map](images/01-vpc-resource-map.png)

## Step 2 – Create the security groups

| Group | Inbound |
|---|---|
| Load balancer | 80 from `0.0.0.0/0` |
| Application instances | 80 from the load balancer group |
| RDS | 3306 from the application and admin instances |

## Step 3 – Create the RDS database

Identifier `mysqldb`, MySQL 8.4, `db.t4g.micro`, master user `admin`, public access **No**.

![RDS instance](images/02-rds-instance.png)

## Step 4 – Launch the EC2 instances

One instance in a public subnet for administration, and the application in a private subnet.

![EC2 instances](images/03-ec2-instances.png)

## Step 5 – Create the tables

```bash
git clone https://github.com/Anjali0897/<your-repo>.git
cd <your-repo>/cloth-bank
curl -o global-bundle.pem https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem
mysql -h <RDS-ENDPOINT> -u admin -p --ssl-mode=VERIFY_IDENTITY --ssl-ca=./global-bundle.pem < database/init.sql
```

**Result:** `donors` and `volunteers` tables in the `clothbank` database.

![MySQL tables](images/04-mysql-tables.png)

## Step 6 – Install the application

Each instance needs Apache, PHP with `pdo_mysql`, the project files and these environment variables:

`DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_SSL_CA`, `ADMIN_PASSWORD`

> TODO: add your install commands or user data here. Never commit real passwords.

## Step 7 – Load balancer and Auto Scaling

1. Create a target group (HTTP 80), health check path `/cloth-donation-facts.html`.
2. Create the internet-facing ALB `Cloth-ASG-1` in `pub-sub-1` and `pub-sub-2`.
3. Create the Auto Scaling group in the private subnets and attach the target group.
4. With more than one instance, enable target group stickiness.

## Final result

The app is live behind the AWS Application Load Balancer:

![Cloth Bank website](images/05-app-via-alb.png)

**Volunteer signup**

![Signup](images/06-signup-success.png)

**Clothes donation**

![Donation](images/07-donation-success.png)

**Find donors**

![Donor list](images/08-find-donors.png)

---

## 🛠️ Troubleshooting

| Problem | Fix |
|---|---|
| `ERR_CONNECTION_TIMED_OUT` on the ALB address | Put the ALB in public subnets and allow port 80 |
| 502 / 503 from the ALB | Check target health and that Apache is running |
| App cannot reach the database | Check `DB_HOST` and the RDS security group (3306) |
| "The form expired" with several instances | Enable target group stickiness |

## 👩‍💻 Author

**Anjali** – Cloth Bank DevOps project
