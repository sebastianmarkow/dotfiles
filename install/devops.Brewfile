# make devops — Kubernetes, containers, IaC.
# Third-party items are trusted one by one (Homebrew requires tap trust).

brew "act"                  # act - run GitHub Actions locally
brew "argo"                 # Argo Workflows - Kubernetes workflow engine
brew "argocd"               # Argo CD - GitOps continuous delivery
brew "dive"                 # Dive - Docker image layer explorer
brew "fluxcd/tap/flux", trusted: true  # Flux - GitOps toolkit (core "flux" is a different tool)
brew "hadolint"             # Hadolint - Dockerfile linter
brew "helm"                 # Helm - Kubernetes package manager
brew "istioctl"             # Istioctl - Istio service mesh CLI
brew "k9s"                  # K9s - TUI Kubernetes cluster manager
brew "kind"                 # kind - Kubernetes in Docker
brew "krew"                 # krew - kubectl plugin manager (pulls in kubectl)
brew "kubecolor"            # kubecolor - colorized kubectl output
brew "kubeconform"          # kubeconform - Kubernetes manifest validator
brew "kubectx"              # kubectx - Kubernetes context/namespace switcher
brew "kubeseal"             # kubeseal - Kubernetes secret encryption
brew "kustomize"            # Kustomize - Kubernetes config customizer
brew "lazydocker"           # Lazydocker - TUI Docker manager
brew "opentofu"             # OpenTofu - infrastructure as code (terraform is not in homebrew-core)
brew "popeye"               # Popeye - Kubernetes resource sanitizer
brew "stern"                # Stern - multi-pod log tailer
brew "telepresenceio/telepresence/telepresence-oss", trusted: true  # Telepresence - local-to-cluster dev proxy
brew "terraform-docs"       # terraform-docs - generate Terraform/OpenTofu module docs
brew "terragrunt"           # Terragrunt - Terraform/OpenTofu wrapper
brew "trivy"                # Trivy - IaC/container/secrets security scanner

cask "gcloud-cli"           # Google Cloud SDK - GCP CLI tools
cask "terraform-linters/tap/tflint", trusted: true  # TFLint - Terraform/OpenTofu linter

krew "access-matrix"   # show RBAC access matrix
krew "deprecations"    # find deprecated API usage
krew "get-all"         # list all resources in namespace
krew "kubesec-scan"    # security risk analysis
krew "lineage"         # show owner references chain
krew "neat"            # print clean resource manifests
krew "sniff"           # packet capture in pods
krew "sort-manifests"  # sort YAML manifests
krew "trace"           # trace syscalls in pod
krew "tree"            # show resource ownership tree
krew "who-can"         # show who can perform RBAC actions
