# Homebrew packages by Allen Geer

One Homebrew tap for four Mac tools. Add it once, then install the tools you want.

```sh
brew tap allengeer/brews https://github.com/allengeer/brews.git
```

The full URL is required because the repository is named `brews`. Review the casks before trusting them. On versions of Homebrew without `brew trust`, skip that line.

| Project | Cask | What it installs |
| --- | --- | --- |
| [HotModel](https://github.com/allengeer/hotmodel) | [hotmodel](Casks/hotmodel.rb) | Menu bar model manager and widget |
| [GPU Pipeline](https://github.com/allengeer/gpupipeline) | [gpu-pipeline](Casks/gpu-pipeline.rb) | Shared local inference service and desktop app |
| [LLM Studio](https://github.com/allengeer/llmstudio) | [llmstudio](Casks/llmstudio.rb) | Chat, coding and agent tools, plus GPU Pipeline when needed |
| [Zshart](https://github.com/allengeer/zshart) | [zshart](Casks/zshart.rb) | Opt-in command recovery for interactive Zsh |

The three desktop packages require Apple Silicon and macOS 14 or later. Install from a signed-in desktop session. If you already have a standalone installation, update it with the original installer. The casks check common app locations and package receipts to avoid replacing existing copies.

## HotModel

```sh
brew trust --cask allengeer/brews/hotmodel
brew install --cask allengeer/brews/hotmodel
```

Choose your model folder when setup opens. The [HotModel wiki](https://github.com/allengeer/hotmodel/wiki) covers grouping files and managing model revisions.

## GPU Pipeline

```sh
brew trust --cask allengeer/brews/gpu-pipeline
brew install --cask allengeer/brews/gpu-pipeline
```

[Configure models and inference engines](https://github.com/allengeer/gpupipeline#start-the-service) separately.

## LLM Studio

```sh
brew trust --cask allengeer/brews/gpu-pipeline allengeer/brews/llmstudio
brew install --cask allengeer/brews/llmstudio
```

This cask tracks the Studio development release. On a clean Mac, Homebrew installs GPU Pipeline first. If a standalone service is detected, Studio leaves it in place. Open **LLM Studio Setup** in Applications and select the existing service.

## Zshart

Install the client for local GPUPipeline, on-device Apple Intelligence or local Ollama.

```sh
brew trust --cask allengeer/brews/zshart
brew install --require-sha --cask allengeer/brews/zshart
```

The installer offers to enable Zshart in new interactive Zsh sessions. Answer **y** to add a managed startup block. Otherwise run `zshart init` later. Open a new Terminal window and run `zshart-config status`. The client can run validated low-risk commands automatically and sends filtered history to a local model. Set `ZSHART_HISTORY_DEPTH=0` to disable history. No models are included.

Use `zshart uninit` before uninstalling to remove automatic startup. See the [Zshart guide](https://github.com/allengeer/zshart#readme) for setup and approval controls.

## Upgrade or uninstall

Use the fully qualified cask name, particularly while an older tap is still present. For example, to upgrade HotModel, run

```sh
brew update
brew upgrade --cask allengeer/brews/hotmodel
```

To remove just HotModel, run `brew uninstall --cask allengeer/brews/hotmodel`. Keep the shared tap while any of its casks are installed. If other apps rely on GPU Pipeline, mark it as explicitly installed with `brew tab --installed-on-request --cask gpu-pipeline` before removing Studio.

## Moving from separate taps

Run `brew tap` and `brew list --cask` first. The previous standalone tap repositories are no longer available. If an old tap causes a 404 on update and you have no packages installed from it, use `brew untap` with the previous tap name below.

Adding the shared tap does not transfer ownership of existing installations. For a Homebrew-managed copy, quit the app and back up settings. Fetch the replacement before uninstalling anything. If the fetch fails, keep the existing copy. Use `HOMEBREW_NO_AUTO_UPDATE=1` before individual migration commands if an old remote blocks automatic updates.

For example, after adding the shared tap, migrate a Homebrew-managed HotModel copy with

```sh
brew trust --cask allengeer/brews/hotmodel
brew fetch --cask allengeer/brews/hotmodel
brew uninstall --cask allengeer/hotmodel/hotmodel
brew untap allengeer/hotmodel
brew install --cask allengeer/brews/hotmodel
```

| Previous tap | Cask token |
| --- | --- |
| `allengeer/hotmodel` | `hotmodel` |
| `allengeer/gpupipeline` | `gpu-pipeline` |
| `allengeer/llmstudio` | `llmstudio` |
| `allengeer/zshart` or a local test tap | `zshart` |

If migrating both Studio and GPU Pipeline, remove Studio first with `HOMEBREW_NO_AUTOREMOVE=1`, then remove GPU Pipeline. Install GPU Pipeline from this tap before Studio. Do not uninstall a standalone service as part of this migration.

## Maintaining the tap

Update the version and SHA-256 in the matching file under `Casks/` after publishing an upstream asset. Verify with `brew fetch --cask allengeer/brews/<token>` on the updated tap. Run these checks from a clone on macOS.

```sh
ruby tests/hotmodel.rb
brew ruby tests/gpu-pipeline.rb
ruby tests/llmstudio.rb
```
