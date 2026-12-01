{ ... }:
{
  programs.jjui = {
    enable = true;
    settings = {
      preview.show_at_start = true;

      # Replace the built-in diff; jjui runs actions on the foreground TTY.
      actions = [
        {
          name = "revisions.diff";
          desc = "diff in hunk";
          lua = ''
            local change_id = context.change_id()
            if not change_id or change_id == "" then
              flash({ text = "No revision selected", error = true })
              return
            end

            exec_shell(string.format("hunk show %q", change_id))
          '';
        }
      ];
    };
  };
}
