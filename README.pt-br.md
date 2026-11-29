# Nix Training

🌐 [🇺🇸 English](README.md) | [🇧🇷 Português](README.pt-br.md)

Material do treinamento de Nix criado para a [Gambiconf 2026](https://gambiconf.dev/).

## Como seguir o curso

Para o workshop de três horas, siga [Nix in Three Hours](WORKSHOP.md). O roteiro
marca o conteúdo obrigatório, os exercícios práticos e os limites de tempo. O
[guia do instrutor](FACILITATOR.md) cobre preparação e alternativas para as
demonstrações. Os textos desses dois guias estão em inglês.

Para o curso estendido, comece pelo módulo **00**. Usamos flakes desde o
primeiro exercício, com `nix build`, `nix run` e `nix develop`. O módulo 05
aprofunda o que você já terá utilizado.

Cada exemplo executável tem seu próprio `flake.nix` e `flake.lock` e pode ser copiado separadamente. Execute os comandos **dentro do diretório do exemplo**. O flake da raiz serve para manter o repositório e construir a VM do curso.

Mantenha os arquivos de lock fornecidos: todos os exemplos usam a mesma revisão do nixpkgs para reaproveitar downloads. A revisão suporta Linux x86_64, Linux ARM64 e macOS Apple Silicon. Em um Mac Intel, faça os exercícios na VM Linux x86_64.

## Slides em PDF

Os slides dos módulos 01 a 07 são escritos em Markdown no diretório
[`slides/`](slides/README.md). Os textos dos módulos continuam sendo a fonte
detalhada e canônica. No Linux, `make slides` gera os sete PDFs e a apresentação
completa; `make slides-check` valida os arquivos gerados.

## Módulos

Os textos dos módulos estão em inglês. O [glossário](GLOSSARY.md), também em inglês, cita as definições oficiais dos termos usados nos primeiros módulos. As páginas do manual do Nix são citadas na versão 2.35, a mesma usada pela VM do treinamento.

| # | Módulo | Conteúdo |
|---|---|---|
| 00 | [Primeiros passos](00-getting-started/README.md) | executar um flake, construir um pacote e inspecionar o lock |
| 01 | [Linguagem Nix](01-nix-language/README.md) | tipos, funções, escopo, strings e builtins |
| 02 | [Nix store](02-nix-store/README.md) | caminhos, dependências, perfis e caches |
| 03 | [Derivações](03-derivations/README.md) | derivação básica, GNU Hello e geração de HTML |
| 04 | [Ambientes de desenvolvimento](04-shells/README.md) | `devShells`, ferramentas leves e ambientes de compilação |
| 05 | [Flakes em profundidade](05-flakes/README.md) | composição, atualização de inputs, sistemas e checks |
| 06 | [Nixpkgs](06-nixpkgs/README.md) | empacotamento, `callPackage`, overrides e overlays |
| 07 | [NixOS](07-nixos/README.md) | configuração do sistema, sistema de módulos, servidor web, gerações, rollback e testes com VMs |
| 08 | [Infraestrutura declarativa](08-declarative-infra/README.md) | instalação remota, Terraform e cache binário |

## VM do treinamento

As [releases](https://github.com/PerplexSystems/nix-training/releases/latest) oferecem imagens qcow2 para x86_64 e ARM64. O comando `make run VM_MEMORY=2048` seleciona a arquitetura, inicia a VM com 2 GiB de RAM e encaminha SSH para `127.0.0.1:2222`. Usuário e senha: `gambi` / `gambi`. As alterações da VM são descartadas ao sair.

Pull requests constroem e validam as duas arquiteturas, sem enviar imagens para o armazenamento de artefatos do Actions. Na branch `main`, cada imagem validada é anexada diretamente a uma release em rascunho. A release só é publicada e marcada como mais recente quando os dois jobs passam e os dois arquivos estão completos. Execuções interrompidas podem deixar um rascunho não publicado; repetir os jobs que falharam reutiliza esse rascunho.

A imagem atualizada inclui um diretório editável `~/nix-training`, o nixpkgs fixado, as dependências dos exercícios principais, o exercício opcional de `icat` e as ferramentas de rebuild. Comece com `cd ~/nix-training/00-getting-started`. O exemplo opcional de devenv exige downloads adicionais. `make test VM_MEMORY=2048` verifica os exercícios principais offline e o ciclo de switch/rollback do servidor web.

Consulte [Training VM](README.md#training-vm) para os comandos de construção, requisitos do QEMU e configuração de SSH.
