# Save Pass — Atividade 04: Widgets de estilização, navegação e entrada

Aplicativo gerenciador de senhas local em Flutter baseado no projeto **Save Pass**, estendido para a atividade individual da disciplina de Desenvolvimento de Aplicações Móveis (DAM).

## Funcionalidades implementadas

- **Navegação para Perfil do Usuário (`/profile`)**: clique no cabeçalho da tela inicial (`HomePage`) para acessar a `ProfilePage` e botão de retorno na `AppBar` para voltar à tela anterior.
- **Formulário com validação (`Form` + `TextFormField`)**:
  - **Nome de usuário**: obrigatório, mínimo de 3 caracteres.
  - **E-mail de recuperação**: obrigatório, formato de e-mail válido.
  - **Senha secreta**: obrigatória, mínimo de 6 caracteres, com opção de mostrar/ocultar senha.
  - Impede o salvamento enquanto houver campos inválidos, exibindo mensagens de erro abaixo de cada campo.
- **Persistência com SQLite**: utiliza `SQlitePasswordController.saveProfile` e `controller.profile` já presentes no projeto para salvar o perfil, atualizar o nome e iniciais na tela inicial e recarregar os dados ao reabrir o aplicativo.
- **Estilização personalizada**: paleta escura personalizada em tons de *Slate*, *Emerald* (`#10B981`) e *Sky* (`#38BDF8`) aplicada em todo o aplicativo.

## Capturas de tela

> Adicione nesta pasta (ou em `screenshots/`) as duas capturas exigidas para a entrega:
> 1. Tela de perfil com os dados preenchidos.
> 2. Tela de perfil exibindo mensagens de validação.
