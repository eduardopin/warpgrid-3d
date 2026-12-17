# WarpGrid 3D (`eduardopin/warpgrid-3d`)

Fork especializado do [`cglab-public/warpgrid`](https://github.com/cglab-public/warpgrid) focado em inferência local de modelos 3D (`TRELLIS.2`, `Pixal3D` `sm_89` e integração com `Engine3D Studio`), mantendo **sincronização automática contínua** com o repositório original.

## Arquitetura anti-conflito (por que o sync fica sempre limpo)
Todo o código especializado 3D fica isolado fora dos arquivos quentes do upstream:
- `src/models/wg3d/` — motor CUDA `sm_89` (DiT, DINOv3, FlexiDualGrid, decoders esparsos, projeção Pixal3D, recorte de fundo adaptativo).
- `tests/test_wg3d_*` — testes host e CUDA específicos do motor 3D.
- `Makefile.wg3d` — regras de compilação 3D isoladas (incluídas via uma única linha `-include Makefile.wg3d`).
- Único ponto compartilhado no core: 1 linha (`all_kvs()`) em `src/gguf.hpp`.

## Como o fork permanece sempre atualizado com o upstream
1. **Automático no GitHub Actions (`.github/workflows/sync-upstream.yml`):**
   - Roda a cada **6 horas** (e sob demanda via *Actions → Sync Upstream WarpGrid → Run workflow*).
   - Atualiza o espelho `upstream-main` com `cglab-public/warpgrid:main`.
   - Faz o merge de `upstream/main` em `main`, compila e roda `make -f Makefile.wg3d test-wg3d-host` e faz push automático se tudo estiver verde.
   - Se houver conflito, aborta o merge sem quebrar `main` e abre/atualiza uma Issue com a lista exata de arquivos para resolução segura.
2. **Manual local em 1 comando:**
   ```bash
   ./scripts/sync_upstream.sh --check   # ver quantos commits o upstream avançou
   ./scripts/sync_upstream.sh --merge   # mesclar e rodar testes host 3D
   ./scripts/sync_upstream.sh --push    # mesclar, testar e publicar no origin
   ```

## Build local do motor 3D
```bash
make -f Makefile.wg3d test-wg3d-host   # testes host C++20 (sem GPU)
make -f Makefile.wg3d warpgrid-3d      # binário CUDA sm_89 (TRELLIS.2 & Pixal3D)
```
