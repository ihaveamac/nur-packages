{
  fetchFromGitHub,
  yt-dlp,
}:

yt-dlp.overrideAttrs (
  final: prev: {
    version = "2026.12.06-unstable-2026-12-09";

    src = fetchFromGitHub {
      owner = "yt-dlp";
      repo = "yt-dlp";
      rev = "518fb6b14aceebb8c674a93946150ae71ff01b06";
      hash = "sha256-1bYF/jKwLb4iG9PETup6NtOtRQh+rPAh/MXPaUzV+B0=";
    };

    meta = prev.meta // {
      description = prev.meta.description + " (master branch)";
    };
  }
)
