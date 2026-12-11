{ multiverse, pkgs, ... }:
let
  checkov = multiverse.checkov."3.3.9".overridePythonAttrs (oldAttrs: {
    dependencies = map (
      dependency:
      if (dependency.pname or null) == "ecdsa" then
        dependency.overridePythonAttrs (attrs: {
          disabledTests = (attrs.disabledTests or [ ]) ++ [
            "test_multithreading_with_interrupts"
          ];
        })
      else
        dependency
    ) oldAttrs.dependencies;
  });

  trivy = multiverse.trivy."0.76.0";
in
{
  packages = [
    checkov
    trivy
    pkgs.docker
  ];

  devcontainer.enable = true;

  files."trivy.yaml".yaml = {
    scan = {

      skip-dirs = [
        ".devenv"
      ];
    };
  };

  git-hooks.hooks = {
    trim-trailing-whitespace.enable = true;
    check-added-large-files.enable = true;
    shellcheck.enable = true;
    check-json.enable = true;
    check-yaml.enable = true;
    check-toml.enable = true;
    check-executables-have-shebangs.enable = true;

    checkov = {
      enable = true;
      name = "Checkov";
      entry = "${checkov}/bin/checkov";
      args = [
        "--framework"
        "dockerfile"
        "-d"
        "."
      ];
      # files = "\.(tf|tofu)$";
      language = "system";
      require_serial = true;
      pass_filenames = false;
    };

    trivy = {
      enable = true;
      name = "Trivy";
      entry = "${trivy}/bin/trivy";
      args = [
        "-c"
        "trivy.yaml"
        "config"
        "."
        "--exit-code=1"
      ];
      # files = "\.(tf|tofu|tfvars)$";
      language = "system";
      require_serial = true;
      pass_filenames = false;
    };
  };
}
