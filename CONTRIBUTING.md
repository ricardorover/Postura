# Contributing / Como contribuir

English or Portuguese is welcome. Keep changes focused and add regression tests under Tests. Use synthetic measurements in reports and tests. Do not attach camera frames, credentials or personal data. Code is GPL-3.0-only; external authors also accept the CLA below before merge.

Aceitamos contribuições em português ou inglês. Faça alterações focadas e inclua testes de regressão em Tests. Use dados simulados. Evite imagens da câmera, credenciais e dados pessoais em relatos e testes. O código é GPL-3.0-only; autores externos também aceitam o CLA abaixo antes da integração.

## Checks / Verificação

```sh
xcrun swift-format format -i -r Sources Tests
./test.sh
./build.sh
```

For camera or interface changes, test access denied, calibration, face-only tracking, alerts, pause, lock and unlock on a Mac. Include macOS and Swift versions.

Para mudanças na câmera ou interface, teste permissão negada, calibração, rastreamento só do rosto, alertas, pausa, bloqueio e desbloqueio em um Mac. Informe as versões do macOS e do Swift.

## CLA v1.1 · Antes de integrar / Before merging

Leia o [CLA individual](CLA.md) na versão da branch de destino. Além da GPL pública, o acordo autoriza o Mantenedor Principal a sublicenciar sua contribuição comercialmente, inclusive em software fechado. Cada autor externo deve comentar separadamente no PR, pela própria conta, após a última alteração. Substitua SHA pelo hash completo do último commit da branch do PR. Basta um dos idiomas.

Read the [individual CLA](CLA.md) on the target branch. In addition to the public GPL, it allows the Principal Maintainer to sublicense your contribution commercially, including in closed-source software. After the last change, each external author posts a separate PR comment from their own account. Replace SHA with the full PR head commit hash. Choose either language.

Substitua REPO_ID e OWNER_ID pelos IDs numéricos do repositório de destino e da conta proprietária desse repositório na data do aceite. Use o repositório oficial, não o fork. Confira os valores com o GitHub CLI, substituindo OWNER/REPO pelo nome completo do destino.

Replace REPO_ID and OWNER_ID with the numeric IDs of the target repository and its owner account at acceptance. Use the official repository, not the fork. Replace OWNER/REPO with the full target name in this GitHub CLI command.

```sh
gh api repos/OWNER/REPO --jq '{REPO_ID: .id, OWNER_ID: .owner.id}'
```

> Li e aceito o CLA v1.1 do Postura para minha contribuição neste PR no commit SHA, repositório REPO_ID, conta proprietária OWNER_ID. Tenho autorização para conceder ambas as licenças.

> I have read and accept the Postura CLA v1.1 for my contribution to this PR at commit SHA, repository REPO_ID, owner account OWNER_ID. I am authorized to grant both licenses.

Os comentários são públicos. Não publique dados pessoais ou documentos de autorização. Relatos de bugs sem contribuições não precisam de CLA.

Comments are public. Do not post personal details or authorization documents. Bug reports without contributions do not require a CLA.

### Revisão manual pelo mantenedor / Manual maintainer review

- Confira autores e coautores, titularidade, eventuais autorizações e licenças de terceiros. Suspenda a integração em caso de dúvida.
- Confira e registre os dois IDs e a URL de destino. Confira o SHA atual e os comentários originais. Registre na revisão a versão e o link permanente do CLA na branch de destino, o SHA e os links dos aceites. Preserve em arquivo privado a evidência datada dos comentários, contas e autorizações necessárias.
- Repita a conferência se houver novos commits. Não integre sem os aceites. O CI verifica apenas compilação e testes.

Verify authors, coauthors, rights, permissions and third-party licenses. Verify and record both IDs and the target URL. Record the target branch CLA permalink and version, PR head SHA and acceptance links in the review. Preserve dated evidence privately. Recheck after changes. Do not merge with unresolved rights or missing acceptances. CI only checks the build and tests.
