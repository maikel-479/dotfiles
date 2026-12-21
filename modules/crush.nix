{ inputs, ... }:
{
  imports = [ inputs.charmbracelet.nixosModules.crush ];

  programs.crush = {
    enable = true;
    settings = {
      providers.subq = {
        name = "SubQ";
        type = "completions";
        base_url = "https://api.subq.ai/v1";
        api_key = "$SUBQ_API_KEY";
        auth.kind = "api_key";
        discover_models = false;
        catalog = {
          url = "https://api.subq.ai/v1/models";
          program = ''
            .data
            | map(select(.id | startswith("subq-savant")))
            | map({
                id,
                name,
                context_window: 4194304,
                default_max_tokens: 32000,
                reasoning: {
                  thinking: "always",
                  effort_levels: [
                    { value: "low", display: "Low" },
                    { value: "high", display: "High" },
                    { value: "max", display: "Max" }
                  ],
                  default_effort_level: "high"
                }
              })
          '';
        };
        models = [
          {
            id = "subq-savant-latest";
            name = "SubQ Savant (4M Context)";
            context_window = 4194304;
            default_max_tokens = 32000;
          }
        ];
      };
    };
  };
}
