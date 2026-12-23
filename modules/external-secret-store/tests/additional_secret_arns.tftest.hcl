mock_provider "aws" {
  override_during = plan

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      name = "eu-central-1"
    }
  }
}

mock_provider "kubectl" {}

variables {
  name                = "example/dev"
  controller_role_arn = "arn:aws:iam::123456789012:role/example-external-secrets"
}

run "keeps_default_resource_scope" {
  command = plan

  assert {
    condition = jsondecode(aws_iam_policy.store.policy).Statement[0].Resource == [
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:example/dev*",
    ]
    error_message = "The default policy must grant access only to the store name prefix."
  }
}

run "adds_secret_arns_to_existing_policy" {
  command = plan

  variables {
    kind = "ClusterSecretStore"
    additional_secret_arns = [
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:shared/dev/api-*",
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:shared/dev/database-AbCdEf",
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:shared/dev/worker-??????",
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:shared/dev/api-*",
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:example/dev*",
    ]
  }

  assert {
    condition = jsondecode(aws_iam_policy.store.policy).Statement[0].Resource == [
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:example/dev*",
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:shared/dev/api-*",
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:shared/dev/database-AbCdEf",
      "arn:aws:secretsmanager:eu-central-1:123456789012:secret:shared/dev/worker-??????",
    ]
    error_message = "The policy must include the store name prefix, ARN patterns, and exact ARN once each."
  }
}

run "rejects_unscoped_wildcard" {
  command = plan

  variables {
    additional_secret_arns = ["*"]
  }

  expect_failures = [var.additional_secret_arns]
}
