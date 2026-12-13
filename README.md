# Sábado Sombrio — Estúdio de Shorts

Agente criativo para o canal **Sábado Sombrio**: Shorts dark com estética de desenho animado dos anos 80.

`agente/index.html` é uma página única, sem dependências, com:

- briefing por nicho, tema, duração e tom;
- geração de ganchos, roteiro, cenas cronometradas, prompts 9:16, CTA, descrição e hashtags;
- escritório de goblins animados mostrando qual etapa está em andamento;
- identidade visual do canal (nome, mascote, paleta, tipografia, bio, prompts de avatar e banner);
- lista das skills usadas em cada etapa da produção;
- geração de vídeo por cena com a API do Gemini (Veo), usando a sua própria chave.

## Onde cada recurso funciona

| Recurso | Página publicada no claude.ai | Versão local |
|---|---|---|
| Gerar roteiro | sim, com o Claude | sim, com o Gemini (gemini-2.5-flash) usando a sua chave |
| Gerar vídeo com Gemini/Veo | não (o claude.ai bloqueia conexões externas) | sim |

## Rodando localmente (para gerar vídeo com Gemini)

```bash
cd agente
python3 -m http.server 8080
# abra http://localhost:8080
```

1. Na aba **Vídeo (Gemini)**, cole a chave do Google AI Studio, marque "Lembrar" e escolha o modelo Veo.
2. Escolha o nicho e clique em **Gerar roteiro**: sem o Claude disponível, o roteiro sai do Gemini.
3. Volte à aba **Vídeo (Gemini)** e clique em **Gerar vídeo** em uma cena ou em **Gerar todas as cenas**.

A chave vai direto do navegador para `generativelanguage.googleapis.com` e só fica salva se você marcar "Lembrar a chave neste navegador". Cada geração é cobrada na sua conta do Google.

## Instalador para Windows

Baixe e execute `windows/SabadoSombrio-Instalador.exe`.

- Instala em `%LOCALAPPDATA%\SabadoSombrio` e não pede permissão de administrador.
- Cria atalhos na Área de Trabalho e no Menu Iniciar.
- O atalho liga um servidor local (PowerShell, já incluso no Windows) em `http://localhost:8765` e abre o navegador. Ele só aceita conexões deste computador.
- Para desinstalar, use "Desinstalar Sábado Sombrio" no Menu Iniciar ou em Configurações > Aplicativos.

Como o instalador não tem assinatura digital, o Windows pode mostrar "O Windows protegeu o computador". Clique em **Mais informações → Executar assim mesmo**.

Para recompilar depois de mudar a página: `makensis windows/instalador.nsi` (NSIS 3).
