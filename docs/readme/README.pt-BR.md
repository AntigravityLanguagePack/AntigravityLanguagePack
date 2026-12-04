<p align="center"><img src="../../assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity Language Pack

[English](../../README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | **Português (Brasil)** | [Русский](README.ru.md)

Troca nativa do idioma da interface do app para desktop Google Antigravity no Windows e no macOS. Escolha um idioma em **Configurações > Aparência > Idioma de exibição**. A mudança é aplicada na hora, sem reiniciar.

Projeto comunitário não oficial. Sem vínculo com o Google.

<p align="center"><img src="../../assets/screenshots/pt-BR.png" width="800" alt="Antigravity em português (Brasil)"></p>

## Idiomas

Inglês, chinês simplificado, chinês tradicional, japonês, coreano, espanhol, francês, alemão, português (Brasil), russo, ou seguir o idioma do sistema.

Cada idioma tem mais de 5.400 textos e 127 modelos para texto dinâmico (contagens, durações, cotas).

## Instalação

Baixe o pacote mais recente em [Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases).

O instalador pergunta primeiro o idioma: escolha com as setas para cima e para baixo e pressione Enter. Esse idioma é usado no instalador e como idioma de exibição do Antigravity.

Quando a instalação termina com sucesso, o instalador faz a limpeza: a pasta descompactada é excluída depois que a janela dele é fechada, junto com os zips `agy-i18n-*` e as versões antigas descompactadas que estiverem ao lado. Para mantê-los, use `-KeepDownloads` (Windows) ou `--keep-downloads` (macOS).

**Pergunta sobre estrela.** Ao final de uma instalação na janela do instalador, ele oferece dar uma estrela ao projeto no GitHub. Se a CLI do GitHub (`gh`) estiver instalada e conectada, Enter dá a estrela com a sua conta do GitHub; caso contrário, Enter abre a página do GitHub. Pressione `n` para pular. A pergunta aparece só uma vez, e nunca com `-NonInteractive` (Windows) ou `--non-interactive` (macOS).

### Windows

1. Descompacte `agy-i18n-<version>-windows.zip`. Se o Controle Inteligente de Aplicativos estiver ativado, clique com o botão direito no zip, abra Propriedades e marque **Desbloquear** antes de descompactar.
2. Feche o Antigravity por completo, incluindo o ícone na bandeja do sistema.
3. Execute `install.cmd`.

### macOS

1. Descompacte `agy-i18n-<version>-macos.zip`.
2. Feche o Antigravity.
3. Execute `install.command`. Se o macOS bloquear, clique com o botão direito e escolha Abrir, ou execute `bash install.command`.
4. Se o macOS informar que o Terminal foi impedido de modificar apps, permita o Terminal em **Ajustes do Sistema > Privacidade e Segurança > Gerenciamento de Apps** e execute de novo.

### Instalar com um agente de IA

Cole este texto em um agente de programação com IA (por exemplo, o agente do Antigravity). Ele baixa e verifica o pacote e abre o instalador; você escolhe o idioma e fecha o Antigravity.

```text
Instale o pacote de idiomas para Antigravity (https://github.com/AntigravityLanguagePack/AntigravityLanguagePack) neste computador:
1. Verifique o sistema operacional. Só Windows e macOS são suportados; em qualquer outro, pare e me avise.
2. Leia https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest e baixe agy-i18n-<versão>-windows.zip ou agy-i18n-<versão>-macos.zip para a minha pasta Downloads.
3. Calcule o SHA-256 do arquivo e compare com o campo "digest" desse arquivo nos dados da versão. Se forem diferentes, apague o arquivo e pare.
4. Extraia ao lado do zip. No Windows, execute antes Unblock-File no zip.
5. Abra o instalador em uma nova janela em vez de executá-lo aqui. Windows: Start-Process "<pasta extraída>\install.cmd". macOS: open "<pasta extraída>/install.command". Não feche nem force o encerramento do Antigravity; o instalador espera que eu o feche.
6. Diga para eu escolher meu idioma na janela do instalador e fechar o Antigravity quando ele pedir. No final, o instalador pergunta se quero dar uma estrela ao projeto no GitHub.
```

## Desinstalação

- Windows: abra **Configurações > Aplicativos**, encontre "Pacote de idioma do Antigravity" e escolha **Desinstalar**. Ou pressione Win+R, cole `%LOCALAPPDATA%\agy-i18n\uninstall.cmd` e pressione Enter.
- macOS: clique duas vezes em **Desinstalar pacote de idioma do Antigravity** na pasta Aplicativos da sua pasta de usuário (no Finder, pressione Shift+Command+H e abra Aplicativos). Ou execute `bash ~/Library/Application\ Support/agy-i18n/uninstall.command` no Terminal.

O `app.asar` original é reconstruído byte a byte e verificado com SHA-256.

## Atualizações e auto-heal

As atualizações do Antigravity substituem o `app.asar`, o que remove o pacote de idiomas. Dois mecanismos o restauram:

- **Ponte de atualização.** Quando o Antigravity instala uma atualização, um script de execução única espera o instalador, reaplica o pacote e reabre o Antigravity.
- **Auto-heal** (ativado por padrão). Windows: a tarefa agendada `\agy-i18n\AutoHeal` é executada no logon e a cada 5 minutos. macOS: o LaunchAgent `com.agy-i18n.autoheal` é executado quando o `app.asar` muda e a cada 5 minutos. Cada execução leva milissegundos e termina. Se o Antigravity estiver aberto, ele espera você fechá-lo; nunca encerra o processo à força.

**Atualizações do pacote de idioma** (ativadas por padrão). A tarefa de auto-heal também verifica no GitHub se há uma nova versão do pacote, no máximo uma vez a cada 12 horas. A nova versão é baixada, conferida com o SHA-256 que o GitHub publica para cada versão e instalada em segundo plano na próxima vez que o Antigravity estiver fechado; uma notificação avisa quando terminar. Para desativar, execute o instalador com `-NoAutoUpdate` (Windows) ou `--no-auto-update` (macOS). Versões anteriores à 1.4.3 não se atualizam sozinhas: instale a 1.4.3 ou posterior manualmente uma vez.

Logs: `%LOCALAPPDATA%\agy-i18n\logs` (Windows), `~/Library/Application Support/agy-i18n/logs` (macOS).

## Como funciona

- O patcher acrescenta arquivos ao `app.asar` e adiciona uma linha `require` à entrada principal. Nenhum byte original é movido.
- Um preload de sessão roda em um mundo isolado antes dos scripts da página. Sem porta de depuração e sem processo residente. O pacote em si nunca acessa a internet; só a verificação de atualizações descrita acima se conecta ao GitHub.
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
2. Execute `extract-strings.cmd` ou `node src/extract-strings.js`.
3. Anexe a [uma issue](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml) o arquivo `agy-missing-strings.json` gerado na sua área de trabalho.
4. Adicione uma captura de tela do texto não traduzido. Antes de enviar, corte ou desfoque informações pessoais, como nome, e-mail, foto de perfil, títulos de conversas, caminhos de arquivos e nomes de projetos.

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
- Textos adicionados em novas versões do Antigravity ficam em inglês até o dicionário ser atualizado.

## Licença

MIT
