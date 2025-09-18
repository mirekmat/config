#Ensures that python3 installed in homebrew is used
export PATH="/usr/local/opt/python/libexec/bin:$PATH"

#Highlighting
#git clone https://github.com/zsh-users/zsh-syntax-highlighting.git
#echo "source ${(q-)PWD}/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" >> ${ZDOTDIR:-$HOME}/.zshrc
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
ZSH_THEME="agnoster"

export MFEM_DIR=$(brew --prefix mfem)
export CXXFLAGS="-I$MFEM_DIR/include"
export LDFLAGS="-L$MFEM_DIR/lib"
export LD_LIBRARY_PATH="$MFEM_DIR/lib:$LD_LIBRARY_PATH"


alias ll='ls -alF --color=auto'
alias la='ls -A --color=auto' 
alias l='ls -CF --color=auto'

