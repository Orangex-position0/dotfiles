# Rust 镜像
export RUSTUP_DIST_SERVER="https://rsproxy.cn"
export RUSTUP_UPDATE_ROOT="https://rsproxy.cn/rustup"

# HomeBrew 镜像 & 路径
export HOMEBREW_BOTTLE_DOMAIN=https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles
export PATH="/usr/local/bin:$PATH"
export PATH="/usr/local/sbin:$PATH"
export PATH="/opt/homebrew/bin:$PATH"

# bun
export BUN_INSTALL="$HOME/.bun"

# Editor
export EDITOR='vim'
export VISUAL='vim'

# AI Model API Keys
if [[ -r "$ZDOTDIR/env.local.zsh" ]]; then
    source "$ZDOTDIR/env.local.zsh"
fi

# Conda 配置
export PATH="/Users/chengzixu/miniconda/bin:$PATH"

# Conda 初始化
if [ -f "/Users/chengzixu/miniconda/etc/profile.d/conda.sh" ]; then
    . "/Users/chengzixu/miniconda/etc/profile.d/conda.sh"
    conda activate base 2>/dev/null || true
fi

# 终端 HTTP 和 HTTPS 代理
export http_proxy="http://127.0.0.1:7897"
export https_proxy="http://127.0.0.1:7897"
