# Tsoding's Development Environment and Working Speed

**Research date:** 2026-09-11

## Scope and evidence labels

This report describes Alexey "Tsoding" Kutepov's publicly visible setup and workflow, not a reproducible inventory of every machine he uses. It prioritizes his current [personal dotfiles (`rexim/dotfiles`)](https://github.com/rexim/dotfiles), repositories under the official [Tsoding organization](https://github.com/tsoding), and his official [Tsoding](https://www.youtube.com/@Tsoding) and [Tsoding Daily](https://www.youtube.com/@TsodingDaily) channels. The link between `rexim` and Tsoding is direct: the `rexim` GitHub profile names Alexey Kutepov and lists `@tsoding` as his company, while an official setup stream links those dotfiles ([profile](https://github.com/rexim), [setup stream and description](https://www.youtube.com/watch?v=81MdyDYqB-A)).

- **Direct evidence** means a first-party configuration, source file, README, video, or video description explicitly shows or states it.
- **Interpretation** means the speed effect is reasoned from those observed facts. It is not a claim Tsoding necessarily made.

Configuration changes over time. The dotfiles repository was still being updated in 2026, and a recent commit removed `helm-ls-git`, for example ([commit](https://github.com/rexim/dotfiles/commit/89764144fa0a2be8ce0aacbcad48d9668bc4e41b)). Treat this as a dated snapshot, not a canonical setup forever.

## Bottom line

Tsoding's speed is best explained by **a practiced, low-friction feedback loop**; the public evidence does not require exceptional raw typing speed or expensive hardware to explain it:

1. He keeps editing, searching, compiling, error navigation, Git, and project-specific actions close to Emacs ([Emacs configuration](https://github.com/rexim/dotfiles/blob/master/.emacs), [miscellaneous commands](https://github.com/rexim/dotfiles/blob/master/.emacs.rc/misc-rc.el), [Tatr README](https://github.com/tsoding/tatr#the-tool)).
2. He repeatedly converts recurring work into small tools: custom Emacs modes, snippets, reusable C headers, self-rebuilding C build programs, an issue tracker, a screen zoomer, and a video-editing language ([dotfiles tree](https://github.com/rexim/dotfiles), [nob.h](https://github.com/tsoding/nob.h), [Tatr](https://github.com/tsoding/tatr), [Boomer](https://github.com/tsoding/boomer), [Markut](https://github.com/tsoding/markut)).
3. His projects commonly expose one short build command that can also test, run, or start a debugger; compiler diagnostics return to an editor designed to jump through them ([Tatr `nob.c`](https://github.com/tsoding/tatr/blob/main/nob.c), [Emacs compilation configuration](https://github.com/rexim/dotfiles/blob/master/.emacs.rc/misc-rc.el)).
4. The apparent speed is amplified by presentation. Tsoding Daily videos are stream-derived but may have teasers, breaks, footnotes, chapters, and multi-day material; main-channel videos are much shorter editorial products ([four-and-a-half-hour, two-day Daily example](https://www.youtube.com/watch?v=S7FvdaMUTdc), [six-minute edited Emacs video](https://www.youtube.com/watch?v=DMbrNhx2zWQ)).

## Environment

### OS and window management

**Direct evidence:** The public Linux setup uses the i3 tiling window manager. Its configuration assigns `Mod4` shortcuts for directional focus and movement, numbered workspaces, fullscreen, splits, `dmenu_run`, screenshots, and launching a terminal; focus does not follow the mouse ([i3 config](https://github.com/rexim/dotfiles/blob/master/i3/config)). The same config binds `Mod+b` to Tsoding's own Linux screen-zoom application, Boomer, useful for showing small screen regions on stream ([i3 binding](https://github.com/rexim/dotfiles/blob/master/i3/config), [Boomer README](https://github.com/tsoding/boomer#boomer)). Current Tatr documentation says that tool supports Linux only, and Boomer is explicitly for Linux ([Tatr README](https://github.com/tsoding/tatr#the-tool), [Boomer README](https://github.com/tsoding/boomer#boomer)).

**Caveat:** This strongly supports Linux/i3 as the main public development environment, but the dotfiles also contain Windows deployment support and old machine-specific display scripts. It does not prove that every video or current machine uses the same OS, display layout, or window manager ([dotfiles README](https://github.com/rexim/dotfiles#requirements), [display scripts](https://github.com/rexim/dotfiles/tree/master/.screenlayout)).

**Interpretation:** Tiling, fixed workspaces, and direct focus keys remove window hunting and make editor/output/application layouts repeatable. This saves small amounts of time continuously and makes rapid switching look especially fluid on video.

### Terminal, shell, and multiplexer

**Direct evidence:** The published i3 config launches `st` on `Mod+Return` ([i3 config](https://github.com/rexim/dotfiles/blob/master/i3/config)). The repository README still lists `zsh` with Oh My Zsh, `tmux`, and `rxvt-unicode`; the tmux config changes the prefix to `C-x`, selects Emacs-style mode/status keys, and removes escape delay ([requirements](https://github.com/rexim/dotfiles#requirements), [tmux config](https://github.com/rexim/dotfiles/blob/master/.tmux.conf)). An older URxvt configuration uses Iosevka, no scrollbar, clickable URLs, and font-resize keys ([Xresources](https://github.com/rexim/dotfiles/blob/master/.Xresources)).

**Evidence gap:** There is no current public `.zshrc`, and the Linux manifest comments out Xresources while i3 names `st`. Therefore `st` is the best current terminal evidence, but the current interactive shell and whether tmux is used in every session are not reliably established ([Linux manifest](https://github.com/rexim/dotfiles/blob/master/MANIFEST.linux)).

### Editor and configuration

**Direct evidence:** Emacs is the primary, deeply configured editor. The setup disables tool/menu/scroll bars, uses Iosevka and Gruber Darker, enables line numbers, whitespace cleanup, `company-mode`, Yasnippet, Magit, Dired, Ido/Smex, Helm commands, multiple cursors, compilation support, and language modes ([`.emacs`](https://github.com/rexim/dotfiles/blob/master/.emacs)). The two-hour official video *Configuring Emacs on My New Laptop* links the same dotfiles and custom `simpc-mode`, theme, and Magit ([video](https://www.youtube.com/watch?v=81MdyDYqB-A)).

He does not merely install language support. The dotfiles contain custom major modes for C/C++, C3, Jai, Porth, FASM, BASM, Umka, Noq, and other languages; `simpc-mode` is a deliberately small C-family mode implementing syntax, highlighting, comments, and indentation itself ([local modes](https://github.com/rexim/dotfiles/tree/master/.emacs.local), [`simpc-mode.el`](https://github.com/rexim/dotfiles/blob/master/.emacs.local/simpc-mode.el)). His edited video *The Annoying Usefulness of Emacs* specifically cites `multiple-cursors.el`, which is also configured with keys for editing lines and selecting repeated occurrences ([video](https://www.youtube.com/watch?v=DMbrNhx2zWQ), [configuration](https://github.com/rexim/dotfiles/blob/master/.emacs)).

Vim is present as a compact fallback with relative and absolute line numbers, incremental smart-case search, `gf` file opening, and a timestamp mapping, but its configuration is much smaller than Emacs's ([`.vimrc`](https://github.com/rexim/dotfiles/blob/master/.vimrc)).

**Interpretation:** Emacs acts as a programmable workbench rather than only a text editor. The speed gain comes from preserving context: repeated actions become commands and keys, while search, build output, file management, and Git remain navigable buffers. The custom modes also show willingness to implement the minimum useful support rather than wait for a full IDE integration.

## The Edit-Build-Run Loop

### Languages, compilers, and builds

**Direct evidence:** Tsoding works across many languages, but recent public work is especially C/C++-heavy. The editor config enables a broad set of modes, while recent official uploads and repositories show C, C++, Jai, Go, Pascal/Godot experiments, assembly, and others ([Emacs modes](https://github.com/rexim/dotfiles/blob/master/.emacs), [Tsoding Daily](https://www.youtube.com/@TsodingDaily), [organization repositories](https://github.com/orgs/tsoding/repositories)). It would be inaccurate to reduce the workflow to one language.

For C/C++, `nob.h` is central. Its first-party description says a C compiler bootstraps a build program, after which that program builds everything else; Tsoding says he actively uses it in many projects ([nob.h README](https://github.com/tsoding/nob.h#nobuild-idea)). The library includes a self-rebuild facility, command construction/execution, filesystem utilities, and optional parallel build examples ([header and examples](https://github.com/tsoding/nob.h/tree/main/how_to)). Projects commonly vendor the one header and a `nob.c` recipe, avoiding a separate Make/CMake language ([Tatr tree](https://github.com/tsoding/tatr), [nob.h usage](https://github.com/tsoding/nob.h#how-to-use-the-library-in-your-own-project)).

Tatr's build program demonstrates the resulting one-command loop. It can choose `cc`, GCC, Clang, or TCC; applies warnings and `-ggdb`; can build, run tests, run the program, or prefix it with `gf2`; and embeds Git/compiler/build information ([Tatr `nob.c`](https://github.com/tsoding/tatr/blob/main/nob.c)).

**Interpretation:** A self-rebuilding, project-local build executable lowers recall and setup costs. The recipe is ordinary C, versioned beside the project, and can encode build, test, run, generated-file, and debug orchestration behind a small command surface. Fast compilers and small projects further shorten feedback, but no cross-project benchmark was found.

### Command execution and navigation

**Direct evidence:** Emacs is configured for interactive command narrowing (`smex`), file/buffer selection (`ido`), recent files, filename search, Git grep, headings, selected-text recursive grep, Dired, and Imenu ([`.emacs`](https://github.com/rexim/dotfiles/blob/master/.emacs), [`misc-rc.el`](https://github.com/rexim/dotfiles/blob/master/.emacs.rc/misc-rc.el)). Compilation output auto-scrolls and receives ANSI coloring; Emacs's compilation mode recognizes source locations and supports jumping among errors ([`misc-rc.el`](https://github.com/rexim/dotfiles/blob/master/.emacs.rc/misc-rc.el), [Emacs compilation-mode manual](https://www.gnu.org/software/emacs/manual/html_node/emacs/Compilation-Mode.html)). Tatr says its CLI is specifically optimized for Emacs compilation mode ([Tatr README](https://github.com/tsoding/tatr#the-tool)).

The window-manager layer mirrors this approach: launch, focus, move, split, workspace, screenshot, display-layout, lock, and zoom actions all have direct keys ([i3 config](https://github.com/rexim/dotfiles/blob/master/i3/config)).

**Interpretation:** The important property is not any one fuzzy finder. It is a consistent command vocabulary with minimal pointer use: search by intent, jump directly to results, compile, jump to an error, edit, and repeat.

### Debugging and testing

**Direct evidence:** The dotfiles contain GDB defaults for pending breakpoints and Intel disassembly, plus a detailed `gf2` layout with source, executable, breakpoints, stack, locals, registers, watch, commands, and console panes ([`.gdbinit`](https://github.com/rexim/dotfiles/blob/master/.gdbinit), [`gf2_config.ini`](https://github.com/rexim/dotfiles/blob/master/gf2_config.ini)). `gf` describes itself as a GDB frontend for Linux ([official repository](https://github.com/nakst/gf)). Tatr's build recipe compiles debug information, enables Clang MemorySanitizer when selected, and starts `gf2` through its `-run -debug` path ([Tatr `nob.c`](https://github.com/tsoding/tatr/blob/main/nob.c)).

That recipe also contains focused tests which run the built CLI, capture stdout/stderr, assert expected success or failure, compare exact output, and stop immediately on failure; `-test` builds and runs both internal and command-level tests ([Tatr `nob.c`](https://github.com/tsoding/tatr/blob/main/nob.c)). Recent video chapters openly include tracing a failed `cmd_run()` and repeated debugging rather than presenting an error-free process ([*I switched to C...*, 1:26:35](https://www.youtube.com/watch?v=i3WsCXjl1Gg&t=5195s)).

**Interpretation:** Tests and debugger startup are made modes of the same build command, so verification is not a separate tool-selection exercise. Exact-output tests are quick regression checks for parser/CLI work. This is real throughput: failures become localized and repeatable instead of being reasoned about abstractly.

## Reuse and Automation

### Reusable code and templates

**Direct evidence:** The dotfiles contain Yasnippet templates for common C/C++ structures, includes, `main`, debug output, loops, conditionals, license text, markup, and several other languages ([snippet tree](https://github.com/rexim/dotfiles/tree/master/.emacs.snippets)). The Tatr project vendors Tsoding's reusable `nob.h`, `flag.h`, and `ht.h` libraries under `thirdparty/` ([Tatr tree](https://github.com/tsoding/tatr/tree/main/thirdparty)); their official repositories describe a build library, command-line parser, and generic hash table respectively ([nob.h](https://github.com/tsoding/nob.h), [flag.h](https://github.com/tsoding/flag.h), [ht.h](https://github.com/tsoding/ht.h)).

He also automates his own recurring coordination. The current Tatr system keeps plain Markdown tasks in each project and supplies a CLI designed for Emacs compilation mode; the dotfiles add Emacs commands to create a task from a TODO, open it, grep references, and copy its ID ([Tatr README](https://github.com/tsoding/tatr), [`tatr.el`](https://github.com/rexim/dotfiles/blob/master/.emacs.local/tatr.el)).

**Interpretation:** Snippets save keystrokes, but reusable *concepts* matter more: the same build, dynamic-array/string-view, flag, hash-table, and task patterns recur across projects. Familiar APIs reduce design and lookup latency and let a stream begin near the problem being explored rather than at infrastructure setup.

### Streaming-specific automation

**Direct evidence:** Boomer is Tsoding's own Linux zoomer, launched directly by i3; it can reload configuration and, in developer mode, shaders ([i3 config](https://github.com/rexim/dotfiles/blob/master/i3/config), [Boomer controls](https://github.com/tsoding/boomer#controls)). Markut is his Go program and stack-based language for translating a declarative `MARKUT` file into FFmpeg commands to assemble Tsoding Daily VODs ([Markut README](https://github.com/tsoding/markut)). His global Markut config includes shadow customization, bitrate, and 60-fps output defaults ([dotfile](https://github.com/rexim/dotfiles/blob/master/.markut)). Recent Daily descriptions explicitly say Twitch chat subtitles were generated by Markut or `subchat` ([Markut example](https://www.youtube.com/watch?v=j6Zt6cyJSXc), [`subchat` example](https://www.youtube.com/watch?v=NhceGp6VMhg)).

**Interpretation:** These tools do not make the code compile faster. They reduce presentation and post-production overhead, preserve chat as subtitles instead of occupying the code image, and let Tsoding optimize the development screen for both himself and viewers.

## Why He Appears and Is Fast

| Technique | Evidence | Likely effect |
|---|---|---|
| Tight feedback loops | Emacs compilation buffers plus `nob.c` build/test/run/debug flags ([editor](https://github.com/rexim/dotfiles/blob/master/.emacs.rc/misc-rc.el), [Tatr](https://github.com/tsoding/tatr/blob/main/nob.c)) | **Actual speed:** fewer tool transitions and faster correction. |
| Keyboard-level composition | Dense Emacs, tmux, and i3 bindings ([Emacs](https://github.com/rexim/dotfiles/blob/master/.emacs), [tmux](https://github.com/rexim/dotfiles/blob/master/.tmux.conf), [i3](https://github.com/rexim/dotfiles/blob/master/i3/config)) | **Actual and perceived:** direct transitions with little visible UI navigation. |
| Search instead of browsing | Ido/Smex, Helm find/Git grep/recent files, selected-text grep, Imenu ([config](https://github.com/rexim/dotfiles/blob/master/.emacs)) | **Actual speed:** cost grows less with project size than manual tree navigation. |
| Small tools with local control | Custom modes, Nob, Tatr, Boomer, Markut ([dotfiles](https://github.com/rexim/dotfiles), [Tsoding repositories](https://github.com/tsoding)) | **Actual speed after investment:** recurring friction is encoded once. Up-front tool-building can be slower. |
| Reused infrastructure | Snippets and vendored single-header libraries ([snippets](https://github.com/rexim/dotfiles/tree/master/.emacs.snippets), [Tatr third party](https://github.com/tsoding/tatr/tree/main/thirdparty)) | **Actual speed:** less boilerplate and less API relearning. |
| Hot reload where valuable | Boomer reloads configuration/shaders; a recent project video marks hot-reloading as an explicit development step ([Boomer](https://github.com/tsoding/boomer#developer-capabilities), [Sowon2 video, 21:22](https://www.youtube.com/watch?v=S7FvdaMUTdc&t=1282s)) | **Actual speed:** visual changes can be tested without a full restart. |
| Concrete experiments | Daily chapters show reading dependency source, changing approaches, testing, tracing failures, and debugging ([Raylib source inspection](https://www.youtube.com/watch?v=YhX4FF3uuLU&t=2890s), [two parsing approaches](https://www.youtube.com/watch?v=j6Zt6cyJSXc&t=925s), [failed-command trace](https://www.youtube.com/watch?v=i3WsCXjl1Gg&t=5195s)) | **Actual speed:** uncertainty is resolved with executable evidence rather than prolonged speculation. |
| Editorial compression | Main-channel edited videos coexist with multi-hour stream-derived Daily uploads ([main channel](https://www.youtube.com/@Tsoding), [Daily channel](https://www.youtube.com/@TsodingDaily)) | **Perceived speed:** dead ends, waiting, and repetition can be shortened or omitted. |

The transferable lesson is to optimize **latency between intention and trustworthy feedback**, not words per minute. Learn a small command set deeply; keep builds deterministic and close to the project; make test/debug/run cheap variants of one command; search and jump rather than browse; and extract a reusable tool only after friction recurs. Tsoding's setup is effective because these layers have been practiced and evolved together, not because copying every binding would instantly reproduce his fluency.

## Caveats and evidence gaps

- **Practice is a major hidden variable.** The dotfiles date to 2013 and show hundreds of commits, while the channels contain years of programming sessions ([dotfiles history](https://github.com/rexim/dotfiles/commits/master), [Tsoding Daily](https://www.youtube.com/@TsodingDaily)). A new user adopting Emacs/i3/Nob will initially be slower.
- **Videos are not stopwatches.** Even Daily uploads can contain teasers, chaptering, breaks, footnotes, or multiple days. Main-channel pieces are often dramatically shorter than the stream-derived material, so editorial compression is a reasonable inference, not a measured speedup. Daily descriptions identify many uploads as streamed live, providing better evidence of the messy process than short polished pieces ([live-derived example](https://www.youtube.com/watch?v=j6Zt6cyJSXc), [offline example](https://www.youtube.com/watch?v=im2rlDgNlrQ), [six-minute main-channel example](https://www.youtube.com/watch?v=DMbrNhx2zWQ)).
- **Hardware is not reliably documented enough here.** Machine-specific scripts mention Lenovo-style hostnames (`B590`, `G50`), and a helper is named `hhkb-i3`, but those names do not establish current CPU/RAM/GPU or even prove a current HHKB model ([display scripts](https://github.com/rexim/dotfiles/tree/master/.screenlayout), [`hhkb-i3`](https://github.com/rexim/dotfiles/blob/master/bin/hhkb-i3)). The official keyboard short links only a QWERTY reference, so this report deliberately makes no hardware-performance claim ([video](https://www.youtube.com/watch?v=lM2Gf-WhwXI)).
- **The current shell is uncertain.** The README requires zsh/Oh My Zsh, but no current `.zshrc` is published; terminal evidence also spans old URxvt settings and a current i3 `st` command ([README](https://github.com/rexim/dotfiles#requirements), [tree](https://github.com/rexim/dotfiles), [i3 config](https://github.com/rexim/dotfiles/blob/master/i3/config)).
- **No defensible typing-speed or productivity benchmark was found.** Claims about saved time are qualitative interpretations of reduced interaction steps, reuse, and feedback-loop design.
- **Private and ephemeral state is missing.** Local Emacs shadow configuration is loaded if present, OBS scenes/hotkeys are not in these dotfiles, and temporary per-project commands may not be committed ([`.emacs`](https://github.com/rexim/dotfiles/blob/master/.emacs)).

## Primary sources

- [Tsoding official website](https://tsoding.github.io/) and its links to official GitHub, YouTube, and Twitch accounts
- [`rexim/dotfiles`](https://github.com/rexim/dotfiles): [Emacs](https://github.com/rexim/dotfiles/blob/master/.emacs), [misc commands](https://github.com/rexim/dotfiles/blob/master/.emacs.rc/misc-rc.el), [custom modes](https://github.com/rexim/dotfiles/tree/master/.emacs.local), [snippets](https://github.com/rexim/dotfiles/tree/master/.emacs.snippets), [i3](https://github.com/rexim/dotfiles/blob/master/i3/config), [tmux](https://github.com/rexim/dotfiles/blob/master/.tmux.conf), [Vim](https://github.com/rexim/dotfiles/blob/master/.vimrc), [GDB/GF](https://github.com/rexim/dotfiles/blob/master/.gdbinit), and [Markut defaults](https://github.com/rexim/dotfiles/blob/master/.markut)
- [`tsoding/nob.h`](https://github.com/tsoding/nob.h), [`tsoding/tatr`](https://github.com/tsoding/tatr), [`tsoding/markut`](https://github.com/tsoding/markut), and [`tsoding/boomer`](https://github.com/tsoding/boomer)
- Official [Tsoding](https://www.youtube.com/@Tsoding) and [Tsoding Daily](https://www.youtube.com/@TsodingDaily) videos linked inline, especially [the 2024 Emacs setup stream](https://www.youtube.com/watch?v=81MdyDYqB-A), [the short Emacs demonstration](https://www.youtube.com/watch?v=DMbrNhx2zWQ), and recent build/debug/project streams cited above
- Tool documentation used only to explain observed behavior: [GNU Emacs compilation mode](https://www.gnu.org/software/emacs/manual/html_node/emacs/Compilation-Mode.html) and the [`gf` GDB frontend repository](https://github.com/nakst/gf)
