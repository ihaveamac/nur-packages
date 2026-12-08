{
  fetchFromGitHub,
  yt-dlp,
}:

yt-dlp.overrideAttrs (
  final: prev: {
    version = "2026.12.06-unstable-2026-12-08";

    src = fetchFromGitHub {
      owner = "yt-dlp";
      repo = "yt-dlp";
      rev = "65bef5dc8cfe1776c4d79da35e439dbdbb13a708";
      hash = "sha256-ZOAyN7z1v6EW56NV/qMcLH/Q173KqhjfNfhdqndHeZk=";
    };

    meta = prev.meta // {
      description = prev.meta.description + " (master branch)";
    };
  }
)
