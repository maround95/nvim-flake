{
  lib,
  vimUtils,
  fetchFromGitHub,
}:
vimUtils.buildVimPlugin rec {
  pname = "atone.nvim";
  version = "f0f92d6e639d97e1fa653bc69807ed839c390023";
  src = fetchFromGitHub {
    owner = "XXiaoA";
    repo = "atone.nvim";
    rev = version;
    hash = "sha256-WuFCOpeS3ZNwpk5fwx9ETTOaqli73JxW3KtRwP2NYHc=";
  };
  doCheck = false;
  meta = {
    homepage = "https://github.com/XXiaoA/atone.nvim";
    license = lib.licenses.mit;
  };
}
