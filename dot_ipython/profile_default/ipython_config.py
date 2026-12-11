# IPython settings, mainly for the sway scratchpad calculator (Alt+p).
c = get_config()  # noqa: F821  (provided by IPython when it loads this file)

# Start straight at the prompt, and close with Ctrl+D without a question.
c.TerminalIPythonApp.display_banner = False
c.TerminalInteractiveShell.confirm_exit = False
# Dark terminal: colours for a dark background.
c.InteractiveShell.colors = "linux"
