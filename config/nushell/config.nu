$env.config = {
  show_banner: false,
  buffer_editor: "zed",
  history: {
    file_format: sqlite,
    max_size: 1_000_000,
    sync_on_enter: true,
    isolation: true
  }
}

alias ai = atuin ai inline
