{
  fetchFromGitHub,
  yt-dlp,
}:

yt-dlp.overrideAttrs (
  final: prev: {
    version = "2026.11.23-unstable-2026-12-01";

    src = fetchFromGitHub {
      owner = "yt-dlp";
      repo = "yt-dlp";
      rev = "3345986010358b98f4f702db4ee530aa5d2fd9dc";
      hash = "sha256-3A78rUH9iJGW/XNFU1sS/Wm8KTvGHcJeQLPF9vfzgEk=";
    };

    meta = prev.meta // {
      description = prev.meta.description + " (master branch)";
    };
  }
)
