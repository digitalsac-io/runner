# DigiSAC Runner Image

Imagem de job personalizada para Forgejo/Gitea Actions do DigiSAC, criada para substituir imagens genéricas grandes como `catthehacker/ubuntu`.

## Base atual

- Node.js **26.7.0**
- Debian **13 Trixie Slim**
- Docker CLI **29.7.2**
- Docker Buildx
- Docker Compose
- Git + Git LFS
- curl, jq, SSH, rsync, tar, zip, zstd e certificados

A imagem não instala daemon Docker. O job usa o Docker/DinD já configurado no Forgejo Runner através de `DOCKER_HOST`.

## Por que esta imagem é menor

Não inclui Android SDK, Java, .NET, Go, Rust, browsers, editores, FFmpeg, PM2 nem ferramentas de cloud que o pipeline do DigiSAC não utiliza.

## Publicação principal: GHCR

Crie um repositório GitHub, por exemplo:

```text
digitalsac/digisac-runner-image
```

Suba estes arquivos. O workflow `.github/workflows/publish.yml` publica automaticamente:

```text
ghcr.io/digitalsac/digisac-job:latest
ghcr.io/digitalsac/digisac-job:sha-...
```

Ao criar uma tag Git:

```bash
git tag v1.0.0
git push origin v1.0.0
```

serão publicados também:

```text
ghcr.io/digitalsac/digisac-job:1.0.0
ghcr.io/digitalsac/digisac-job:1.0
```

Depois da primeira publicação, deixe o package público no GHCR para o Forgejo Runner conseguir baixar sem autenticação prévia.

## Publicar manualmente no Docker Hub

```bash
docker login docker.io
REGISTRY=docker.io/digitalsac VERSION=1.0.0 ./build-and-push.sh
```

Isso publica AMD64 e ARM64:

```text
docker.io/digitalsac/digisac-job:1.0.0
docker.io/digitalsac/digisac-job:latest
```

## Publicar manualmente no GHCR

```bash
docker login ghcr.io
REGISTRY=ghcr.io/digitalsac VERSION=1.0.0 ./build-and-push.sh
```

## Publicar somente AMD64

```bash
PLATFORMS=linux/amd64 REGISTRY=ghcr.io/digitalsac VERSION=1.0.0 ./build-and-push.sh
```

## Forgejo Runner usando GHCR

Use o conteúdo de `runner-config-ghcr.yml` no seu `/opt/forgejo-runner/data/runner-config.yml`:

```yaml
runner:
  capacity: 2
  labels:
    - ubuntu-latest:docker://ghcr.io/digitalsac/digisac-job:1.0.0
    - digisac-build:docker://ghcr.io/digitalsac/digisac-job:1.0.0
```

Depois:

```bash
chown 1001:1001 /opt/forgejo-runner/data/runner-config.yml
chmod 600 /opt/forgejo-runner/data/runner-config.yml
cd /opt/forgejo-runner
docker compose restart runner
docker compose logs --since=30s runner
```

O workflow DigiSAC pode continuar com:

```yaml
runs-on: ubuntu-latest
```

ou usar o label explícito:

```yaml
runs-on: digisac-build
```

## Multiarch do DigiSAC

A arquitetura da imagem de job não limita a imagem final do DigiSAC. Com Buildx + QEMU, o pipeline pode continuar publicando:

```text
linux/amd64
linux/arm64
```

## Atualizações

O `dependabot.yml` verifica diariamente novas versões das imagens Docker usadas no `Dockerfile` e semanalmente novas versões das GitHub Actions. Assim você pode manter Node/Debian/Docker atuais sem usar uma tag totalmente flutuante no ambiente de produção.

Quando atualizar a imagem, gere uma nova versão (`v1.0.1`, `v1.1.0`, etc.) e depois atualize o label do Forgejo Runner.

## Segurança

- Não coloque tokens, senhas ou chaves SSH no Dockerfile.
- Não coloque credenciais em `ARG` ou `ENV`.
- Use Secrets do Forgejo/GitHub e BuildKit Secrets.
- Mantenha o package público apenas se a imagem contiver exclusivamente ferramentas públicas, como esta imagem.
