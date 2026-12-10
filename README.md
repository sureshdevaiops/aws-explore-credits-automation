<div align="center">

# AWS Explore Credits Automation

### Earn up to $100 in additional AWS credits

![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?style=for-the-badge)
![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?style=for-the-badge)
![Git](https://img.shields.io/badge/Git-Version_Control-F05032?style=for-the-badge)

**Learn · Automate · Practice DevOps**

</div>

## AWS Explore activities

| Service | Activity | Potential reward |
|---|---|---:|
| AWS Amplify | Deploy a full-stack web app | $20 |
| AWS Lambda | Create a web app | $20 |
| Amazon Bedrock | Use a foundation model in the playground | $20 |
| Amazon RDS | Create an Aurora or RDS database | $20 |
| Amazon DynamoDB | Create your first DynamoDB table | $20 |
| AWS Budgets | Set up a cost budget | $20 |
| Amazon EC2 | Launch an instance | $20 |
| **Maximum Explore reward** | | **$100** |

> [!IMPORTANT]
> Seven activities are listed, but the reward is capped at $100 for the account shown. AWS determines eligibility and completion. Resource creation alone does not guarantee credits.

## Prerequisites

- Eligible AWS practice account and authorized IAM credentials
- Git Bash, AWS CLI and Terraform installed
- Review repository configuration, required inputs, permissions and expected costs before deployment

## Step 01 — Open AWS Console Home

Sign in to your practice account and click the AWS logo in the top-left corner.

![AWS Console Home](screenshots/01-step.png)

## Step 02 — Check AWS Explore credits

Scroll to **Explore AWS**, select **Earn AWS credits**, and check **Total credits earned**. Use the page selector to see all seven activities.

**Page 1 — Amplify, Lambda, Bedrock, RDS and DynamoDB**

![Explore AWS page 1](screenshots/02-step.png)

**Page 2 — AWS Budgets and EC2**

![Explore AWS page 2](screenshots/02-budgets-ec2.png)

> [!TIP]
> If you already see **$100 of $100 USD**, no further activity is needed for this reward.

## Step 03 — Copy the repository URL

Click **Code → HTTPS** and copy the full clone URL.

![GitHub clone menu](screenshots/03-clone-url.png)

*Illustrative open Code menu on the original repository screenshot.*

## Step 04 — Clone the repository

Open Git Bash in your local working directory.

![Git Bash clone example](screenshots/04-step.png)

*Illustrative terminal session.*

```bash
git clone https://github.com/MEDASANI-CHARAN/aws-explore-credits-automation.git
cd aws-explore-credits-automation
ls -la
```

## Step 05 — Configure AWS credentials

Configure the AWS account where you want to earn credits. Verify the account ID before continuing.

![AWS credentials example](screenshots/05-step.png)

*Illustrative terminal session.*

```bash
aws configure
aws sts get-caller-identity
```

Never use root access keys or commit credentials. Prefer temporary credentials or SSO; temporary keys require a session token.

## Step 06 — Initialize and deploy Terraform

Review the configuration and costs before applying. Auto-approve skips confirmation.

![Terraform deployment example](screenshots/06-step.png)

*Illustrative terminal session.*

```bash
cd terraform
terraform init
terraform apply -auto-approve
```

Allow approximately 10–15 minutes or longer. Some activities may require additional actions in the AWS Console.

## Step 07 — Verify activities and destroy resources

Check activity completion and perform any required additional actions. Destroy lab resources promptly to avoid unnecessary charges.

![Terraform cleanup example](screenshots/07-step.png)

*Illustrative terminal session.*

```bash
terraform destroy -auto-approve
```

Verify cleanup, including resources outside Terraform state. Do not delete state before cleanup.

## Step 08 — Verify your credits

Return to **AWS Console Home → Explore AWS** and check your total credits.

![Expected credits target](screenshots/08-step.png)

*Illustrative $100 completion target, not a verified credit award.*

Navigate to **Billing and Cost Management → Credits** to verify the actual credit balance and expiration dates. Credits may take time to appear.

</div>
