# Tests

Tests use the built-in OpenTofu test framework (`tofu test`, OpenTofu 1.9 or later).

| Level | Folder | What it does | Cost | When it runs |
|---|---|---|---|---|
| Unit | `tests/unit` | Plan only with mocked providers. Checks configuration and security settings. | None | Merge requests into `development` or `main`, and tags |
| Integration | `tests/integration` | Deploys real resources, checks them, destroys them. | Cloud cost while running | Tags, when cloud credentials are set (`integration-tests` job) |

In the GitLab pipeline, the `unit-tests` job also publishes the results as a JUnit test report (**Tests** tab of the pipeline and of the merge request). The script `ci/tofu-json-to-junit.py` converts the output of `tofu test -json` to JUnit XML.

## Run locally

```bash
tofu init
tofu test -test-directory=tests/unit
tofu test -test-directory=tests/integration   # needs cloud credentials
```

## Test cases

| ID | Level | Description | Status |
|---|---|---|---|
| U-01 | Unit | Default variables produce a valid plan with all default tags | done |
| U-02 | Unit | Invalid `name_prefix` is rejected | done |
| U-03 | Unit | Custom `advanced_settings.tags` are merged with the default tags | done |
| U-04 | Unit | DB instance is not publicly accessible and port 5432 is open only to the VPC | done |
| U-05 | Unit | Storage encryption is enabled | done |
| U-06 | Unit | Master password is managed by Secrets Manager, no password in code, secret ARN is an output | done |
| U-07 | Unit | Parameter group sets `rds.force_ssl = 1` and matches the major version | done |
| U-08 | Unit | Automated backups are enabled | done |
| U-09 | Unit | `advanced_settings.backup_retention_days = 0` is rejected | done |
| U-10 | Unit | Database uses two private subnets in two AZs | done |
| U-11 | Unit | Log exports, enhanced monitoring and VPC flow logs are enabled | done |
| U-12 | Unit | `advanced_settings.backup_retention_days` above 35 is rejected | done |
| U-13 | Unit | Parameter group uses a generated name and the instance allows major version upgrades, so changing the engine version works | done |
| U-14 | Unit | With `advanced_settings.skip_final_snapshot = false` the final snapshot name has a per deployment suffix | done |
| U-15 | Unit | `advanced_settings.database_name` that RDS rejects (for example `my-app`) is rejected | done |
| U-16 | Unit | `advanced_settings.master_username` that RDS rejects (for example `1admin`) is rejected | done |
| U-17 | Unit | `name_prefix` ending with a hyphen or with two hyphens in a row (for example `demo-`, `a--b`) is rejected | done |
| U-18 | Unit | `advanced_settings.vpc_cidr` with a prefix length outside /16 to /20 is rejected | done |
| I-01 | Integration | DB instance status is `available` | done |
| I-02 | Integration | Endpoint resolves to private IPs inside the VPC | done |
| I-03 | Integration | Master password secret exists in Secrets Manager (value is not read) | done |

Integration tests are written but have not run against a real cloud account yet.
