"""Pre-apply governance gate validating environment naming and Terraform plan presence."""

import argparse
import os
import sys


ALLOWED_ENVIRONMENTS = {"dev", "uat", "nonprod", "prod"}


def validate_gate(environment: str, directory: str) -> int:
    """Verify environment target and tfplan artifact exist before apply."""
    if environment not in ALLOWED_ENVIRONMENTS:
        print(f"ERROR: Unsupported environment '{environment}'.", file=sys.stderr)
        return 1

    plan_path = os.path.join(directory, "tfplan")
    if not os.path.isfile(plan_path):
        print(f"ERROR: Expected plan artifact not found at '{plan_path}'.", file=sys.stderr)
        return 1

    print(f"Governance gate PASSED for environment '{environment}' ({plan_path}).")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate pre-apply governance gate.")
    parser.add_argument("--env", required=True, help="Target environment (nonprod/prod)")
    parser.add_argument("--dir", required=True, help="Terraform working directory")
    args = parser.parse_args()
    return validate_gate(args.env, args.dir)


if __name__ == "__main__":
    raise SystemExit(main())
