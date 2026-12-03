<p align="center"><img src="assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity Language Pack

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | **Português (Brasil)** | [Русский](README.ru.md)

Troca nativa do idioma da interface do app para desktop Google Antigravity no Windows e no macOS. Escolha um idioma em **Configurações > Aparência > Idioma de exibição**. A mudança é aplicada na hora, sem reiniciar.

Projeto comunitário não oficial. Sem vínculo com o Google.

## Idiomas

Inglês, chinês simplificado, chinês tradicional, japonês, coreano, espanhol, francês, alemão, português (Brasil), russo, ou seguir o idioma do sistema.

Cada idioma tem mais de 4.200 textos e 127 modelos para texto dinâmico (contagens, durações, cotas).

## Instalação

Baixe o pacote mais recente em [Releases](https://github.com/Lucas0623z/AntigravityLanguagePack/releases).

### Windows

1. Descompacte `agy-i18n-<version>-windows.zip`. Se o Controle Inteligente de Aplicativos estiver ativado, clique com o botão direito no zip, abra Propriedades e marque **Desbloquear** antes de descompactar.
2. Feche o Antigravity por completo, incluindo o ícone na bandeja do sistema.
3. Execute `安装.cmd` (instalar).

Não é preciso Node.js nem direitos de administrador.

Opções de `scripts\install.ps1`:

| Opção | Descrição |
|---|---|
| `-Locale <code>` | Idioma inicial: `zh-CN`, `zh-TW`, `ja`, `ko`, `es`, `fr`, `de`, `pt-BR`, `ru`, `en`, `system`. Padrão: `zh-CN`. |
| `-AppDir <path>` | Pasta de instalação do Antigravity, se não estiver no local padrão. |
| `-NoAutoHeal` | Não registra a tarefa de auto-heal. |
| `-NonInteractive` | Não faz perguntas. |

### macOS

1. Descompacte `agy-i18n-<version>-macos.zip`.
2. Feche o Antigravity.
3. Execute `安装.command` (instalar). Se o macOS bloquear, clique com o botão direito e escolha Abrir, ou execute `bash 安装.command`.
4. Se o macOS informar que o Terminal foi impedido de modificar apps, permita o Terminal em **Ajustes do Sistema > Privacidade e Segurança > Gerenciamento de Apps** e execute de novo.

O app não é assinado novamente. A assinatura do Google fica como está e volta a ser totalmente válida após a desinstalação.

## Desinstalação

- Windows: execute `%LOCALAPPDATA%\agy-i18n\卸载.cmd` (desinstalar).
- macOS: execute `~/Library/Application Support/agy-i18n/卸载.command` (desinstalar).

O `app.asar` original é reconstruído byte a byte e verificado com SHA-256.

## Atualizações e auto-heal

As atualizações do Antigravity substituem o `app.asar`, o que remove o pacote de idiomas. Dois mecanismos o restauram:

- **Ponte de atualização.** Quando o Antigravity instala uma atualização, um script de execução única espera o instalador, reaplica o pacote e reabre o Antigravity.
- **Auto-heal** (ativado por padrão). Windows: a tarefa agendada `\agy-i18n\AutoHeal` é executada no logon e a cada 5 minutos. macOS: o LaunchAgent `com.agy-i18n.autoheal` é executado quando o `app.asar` muda e a cada 5 minutos. Cada execução leva milissegundos e termina. Se o Antigravity estiver aberto, ele espera você fechá-lo; nunca encerra o processo à força.

Logs: `%LOCALAPPDATA%\agy-i18n\logs` (Windows), `~/Library/Application Support/agy-i18n/logs` (macOS).

## Como funciona

- O patcher acrescenta arquivos ao `app.asar` e adiciona uma linha `require` à entrada principal. Nenhum byte original é movido.
- Um preload de sessão roda em um mundo isolado antes dos scripts da página. Sem porta de depuração, sem processo residente, sem acesso à rede.
- Só as páginas do próprio Antigravity são traduzidas. Páginas de navegador incorporadas e sites externos são ignorados.
- O texto é substituído no lugar, nos nós de texto existentes; nós nunca são adicionados nem removidos. Voltar para o inglês restaura o texto original.
- Código, terminais, editores, mensagens de chat e títulos de conversas nunca são traduzidos.
- O seletor de idioma clona uma linha de menu suspenso nativa da página de Configurações, então segue as fontes e o estilo do app.
- Menus nativos, menus da bandeja e caixas de diálogo são traduzidos por meio de menus-sombra, para que as consultas de rótulos do próprio Antigravity continuem funcionando.
- A instalação é interrompida se a verificação de integridade ASAR do Electron estiver ativada.

## Segurança

- Inicie o Antigravity com a variável de ambiente `AGY_I18N=off` para ignorar totalmente o pacote de idiomas.
- Qualquer erro dentro do pacote deixa a interface em inglês; ele nunca impede o Antigravity de iniciar.
- Reinstalar o Antigravity pelo instalador oficial sempre restaura o app original.

## Traduções ausentes

Novas versões do Antigravity adicionam textos novos. Para informá-los:

1. Abra o Antigravity e visite as páginas que mostram texto em inglês.
2. Execute `提取未翻译文案.cmd` (extrair textos não traduzidos, Windows) ou `node src/extract-strings.js`.
3. Anexe a uma issue o arquivo `agy-missing-strings.json` gerado na sua área de trabalho.

A ferramenta só lê o cache local da interface e o `app.asar` e não altera nada.

## Desenvolvimento

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

Aumentar `version` em `package.json` e fazer push para `main` publica uma release pelo GitHub Actions.

## Limitações

- Apenas o app para desktop. O Antigravity IDE (fork do VS Code) ainda não é compatível.
- A versão para macOS ainda não foi testada em um Mac real.
- Textos adicionados em novas versões do Antigravity ficam em inglês até o dicionário ser atualizado.

## Licença

MIT
