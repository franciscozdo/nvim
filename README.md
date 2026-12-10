# My Neovim config

Tested on `NVIM v0.11.5`.

## Setup

1.  Clone the repo:
    ```
    git clone https://github.com/franciscozdo/nvim ~/.config/nvim
    ```

2.  Start nvim to trigger installation of plugins and lsp servers.
    ```
    nvim +qall
    ```

3.  Install manually few things ;P

    -   LSPs

    -   Spelling files (unfortunately the polish dictionary is not downloaded automatically).\
        My current dictionary: https://ftp.nluug.nl/vim/runtime/spell/pl.utf-8.spl.
        ```
        mkdir -p ~/.config/nvim/spell
        curl --output-dir ~/.config/nvim/spell -O https://ftp.nluug.nl/vim/runtime/spell/pl.utf-8.spl
        ```

