# shellcheck shell=bash disable=SC2139
# Kubernetes, shared by bash and zsh.
#
# Each shell gets its own private copy of ~/.kube/config (the template), so that
# switching context in one shell does not affect the others. The copy is
# deleted when the shell that created it exits; a KUBECONFIG inherited from a
# parent shell is left alone.

command -v kubectl >/dev/null 2>&1 || return 0

if [ ! -e ~/.kube/config ]; then
    mkdir -p ~/.kube
    touch ~/.kube/config
fi

if [ -z "${KUBECONFIG}" ]; then
    KUBECONFIG="$(mktemp "${TMPDIR}/.kube.XXXXXXXXX")"
    export KUBECONFIG
    cat ~/.kube/config >>"${KUBECONFIG}"
    _DOTTED_OWN_KUBECONFIG="${KUBECONFIG}"
fi

_dotted_kube_cleanup() {
    [ -n "${_DOTTED_OWN_KUBECONFIG}" ] && rm -f -- "${_DOTTED_OWN_KUBECONFIG}"
}
if [ -n "$ZSH_VERSION" ]; then
    zshexit_functions+=(_dotted_kube_cleanup)
else
    trap _dotted_kube_cleanup EXIT
fi

eval "$(kubectl completion "${DOTTED_SHELL}" 2>/dev/null)"

alias k='kubectl'
alias kg='kubectl get'
alias kgp='kubectl get pod'
alias kd='kubectl describe'
alias kdp='kubectl describe pod'
alias kgpw='kubectl get pods -owide'
alias kgpww='kubectl get pods -owide -w'
alias kgpy='kubectl get pods -oyaml'
alias knodeinfo="kubectl get nodes -o custom-columns='Name:metadata.name,Kernel:status.nodeInfo.kernelVersion,Kubelet:status.nodeInfo.kubeletVersion,Runtime:status.nodeInfo.containerRuntimeVersion,Distrib:status.nodeInfo.osImage,Instance:metadata.labels.beta\.kubernetes\.io/instance-type' --sort-by=.metadata.creationTimestamp"
# Reset this shell's kubeconfig from the template
alias kzap='cat ~/.kube/config >| "${KUBECONFIG}"'
alias kind-env='kind get kubeconfig >| "${KUBECONFIG}" ; kubectl cluster-info'

# Set namespace of current context
ksns() { kubectl config set-context --current --namespace="$1"; }
# Pods on a given node
kngp() { kubectl get pods --field-selector="spec.nodeName=$1" --all-namespaces --no-headers -owide; }
# Switch context, and optionally namespace
kgo() {
    if kubectl config use-context "$1" 2>/dev/null && [ -n "$2" ]; then
        kubectl config set-context --current --namespace="$2"
    fi
}

# Containers running on a node using host-net
_kube-get-node-hostnet-containers() {
    kubectl get pods -A --field-selector "spec.nodeName=$1" -ojson |
        jq '.items[] | select( .spec.hostNetwork == true ) | .spec.containers[].name'
}

_kube-check-metadata-server-all-nodes() {
    local node zone nodeip
    while read -r node zone nodeip; do
        if ssh -T -n -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "$nodeip" -- curl -s 169.254.169.254 >/dev/null 2>&1; then
            echo "node $node in $zone is OK"
        else
            echo "node $node in $zone is BROKEN"
        fi
    done < <(kubectl get node -o json | jq -r '.items[] | "\(.metadata.name) \(.metadata.labels["topology.kubernetes.io/zone"]) \(.status.addresses[] | select(.type == "InternalIP") | .address)"')
}

kube-new-worktree() {
    if [ ! -d ~/dev/go/kubernetes-"$1"/go/src/k8s.io/kubernetes ]; then
        git -C ~/dev/go/kubernetes/go/src/k8s.io/kubernetes worktree add ~/dev/go/kubernetes-"$1"/go/src/k8s.io/kubernetes "$1"
    fi
    cd ~/dev/go/kubernetes-"$1"/go/src/k8s.io/kubernetes || return
}
