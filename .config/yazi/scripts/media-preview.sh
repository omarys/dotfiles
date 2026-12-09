#!/usr/bin/env sh
# Rich, compact media metadata previewer for Yazi (piper) using ffprobe + jq.

set -u

file="$1"

if ! command -v ffprobe >/dev/null 2>&1; then
  printf 'ffprobe not found\n'
  exit 0
fi

json=$(ffprobe -v quiet -print_format json -show_format -show_streams -show_chapters "$file" 2>/dev/null)

if [ -z "$json" ] || [ "$json" = "{}" ]; then
  printf 'Unable to read media metadata\n'
  exit 0
fi

if ! command -v jq >/dev/null 2>&1; then
  printf '%s\n' "$json"
  exit 0
fi

printf '%s\n' "$json" | jq -r '
  def esc: "\u001b";
  def reset: "\(esc)[0m";
  def bold: "\(esc)[1m";
  def dim: "\(esc)[2m";
  def cyan: "\(esc)[36m";
  def green: "\(esc)[32m";
  def yellow: "\(esc)[33m";
  def magenta: "\(esc)[35m";
  def blue: "\(esc)[34m";
  def white: "\(esc)[37m";

  def header(t): "\(bold)\(magenta)▎ \(t)\(reset)";
  def kv(k; v): "  \(dim)\(k):\(reset) \(v)";

  def fmt_dur:
    tonumber? // 0 | floor |
    . as $s |
    ($s / 3600 | floor) as $h |
    (($s % 3600) / 60 | floor) as $m |
    ($s % 60) as $sec |
    def pad: tostring | if length < 2 then "0" + . else . end;
    if $h > 0 then "\($h | pad):\($m | pad):\($sec | pad)"
    else "\($m | pad):\($sec | pad)" end;

  def fmt_size:
    tonumber? // 0 |
    if . >= 1073741824 then "\((. / 1073741824 * 100 | round) / 100) GiB"
    elif . >= 1048576 then "\((. / 1048576 * 100 | round) / 100) MiB"
    elif . >= 1024 then "\((. / 1024 * 10 | round) / 10) KiB"
    else "\(.) B" end;

  def fmt_br:
    tonumber? // 0 |
    if . >= 1000000 then "\((. / 1000000 * 100 | round) / 100) Mbps"
    elif . >= 1000 then "\((. / 1000 | round)) kbps"
    elif . > 0 then "\(.) bps"
    else empty end;

  def fmt_fps:
    if . == null or . == "0/0" or . == "" then ""
    else
      (split("/") | map(tonumber? // 0)) as $p |
      if ($p | length) == 2 and $p[1] > 0 then
        (($p[0] / $p[1]) * 1000 | round / 1000) | tostring + " fps"
      else "" end
    end;

  def fmt_codec:
    ascii_upcase |
    if . == "SUBRIP" then "SRT"
    elif . == "HDMV_PGS_SUBTITLE" then "PGS"
    elif . == "DVD_SUBTITLE" then "VOBSUB"
    elif . == "MOV_TEXT" then "TX3G"
    elif . == "WEBVTT" then "VTT"
    else . end;

  def fmt_channels:
    if .channel_layout? and .channel_layout != "" then
      (.channel_layout | gsub("\\(side\\)"; ""))
    elif .channels? == 1 then "1.0"
    elif .channels? == 2 then "2.0"
    elif .channels? == 6 then "5.1"
    elif .channels? == 8 then "7.1"
    elif .channels? then "\(.channels)ch"
    else empty end;

  def flags:
    [
      (if .disposition.default == 1 then "\(green)default\(reset)" else empty end),
      (if .disposition.forced == 1 then "\(yellow)forced\(reset)" else empty end),
      (if .disposition.hearing_impaired == 1 then "\(dim)SDH\(reset)" else empty end),
      (if .disposition.comment == 1 then "\(dim)commentary\(reset)" else empty end)
    ] | if length > 0 then " [\(join(", "))]" else "" end;

  def hdr_tag:
    if .color_transfer == "smpte2084" then " \(yellow)HDR10\(reset)"
    elif .color_transfer == "arib-std-b67" then " \(yellow)HLG\(reset)"
    else "" end;

  def format_label:
    (.format_name // "unknown") as $fn |
    if $fn == "matroska,webm" then "Matroska (MKV)"
    elif ($fn | startswith("mov,mp4")) then "MP4 / QuickTime"
    else (.format_long_name // $fn) end;

  def stream_br:
    (.bit_rate // .tags.BPS // .tags["BPS-eng"] // null) | fmt_br;

  .format as $f |
  (.streams // []) as $streams |
  (.chapters // []) as $chapters |
  ($streams | map(select(.codec_type == "video" and (.disposition.attached_pic // 0) == 0))) as $videos |
  ($streams | map(select(.codec_type == "audio"))) as $audios |
  ($streams | map(select(.codec_type == "subtitle"))) as $subs |
  ($streams | map(select(.codec_type == "attachment" or (.disposition.attached_pic // 0) == 1))) as $attach |

  [
    # Container / General
    header("General"),
    (if ($f.tags.title // $f.tags.TITLE // "") != "" then
      kv("Title"; "\(bold)\($f.tags.title // $f.tags.TITLE)\(reset)")
    else empty end),
    kv("Format"; ($f | format_label)),
    (if $f.duration then kv("Duration"; ($f.duration | fmt_dur)) else empty end),
    (if $f.size then kv("Size"; ($f.size | fmt_size)) else empty end),
    (if $f.bit_rate then kv("Bitrate"; ($f.bit_rate | fmt_br)) else empty end),

    # Video streams
    (if ($videos | length) > 0 then
      "",
      header("Video (\($videos | length))"),
      ($videos | to_entries[] |
        .value as $v |
        ((if ($v.avg_frame_rate // "") != "" and $v.avg_frame_rate != "0/0" then $v.avg_frame_rate else $v.r_frame_rate end) | fmt_fps) as $fps |
        "  \(cyan)#\(.key + 1)\(reset) \(bold)\($v.codec_name // "?" | fmt_codec)\(reset)" +
        (if $v.profile then " \(dim)(\($v.profile))\(reset)" else "" end) +
        (if $v.width and $v.height then "  \($v.width)x\($v.height)" else "" end) +
        (if $fps != "" then " @ \($fps)" else "" end) +
        ($v | hdr_tag),
        (
          [
            (if $v.pix_fmt then $v.pix_fmt else empty end),
            (if $v.color_space and $v.color_space != "unknown" then $v.color_space else empty end),
            ($v | stream_br)
          ] | select(length > 0) | "     \(dim)\(join(" · "))\(reset)"
        )
      )
    else empty end),

    # Audio streams
    (if ($audios | length) > 0 then
      "",
      header("Audio (\($audios | length))"),
      ($audios | to_entries[] |
        .value as $a |
        ($a.tags.language // $a.tags.LANGUAGE // "und") as $lang |
        ($a.tags.title // $a.tags.TITLE // "") as $title |
        (($a.sample_rate | tonumber? // null) | if . then "\((. / 1000 * 10 | round) / 10)kHz" else null end) as $sr |
        "  \(cyan)#\(.key + 1)\(reset) \(blue)[\($lang)]\(reset) \(bold)\($a.codec_name // "?" | fmt_codec)\(reset) " +
        ([ ($a | fmt_channels), $sr, ($a | stream_br) ] | map(select(. != null and . != "")) | join(" · ")) +
        (if $title != "" then " \(dim)— \($title)\(reset)" else "" end) +
        ($a | flags)
      )
    else empty end),

    # Subtitle streams
    (if ($subs | length) > 0 then
      "",
      header("Subtitles (\($subs | length))"),
      ($subs | to_entries[] |
        .value as $s |
        ($s.tags.language // $s.tags.LANGUAGE // "und") as $lang |
        ($s.tags.title // $s.tags.TITLE // "") as $title |
        "  \(cyan)#\(.key + 1)\(reset) \(blue)[\($lang)]\(reset) \(bold)\($s.codec_name // "?" | fmt_codec)\(reset)" +
        (if $title != "" then " \(dim)— \($title)\(reset)" else "" end) +
        ($s | flags)
      )
    else empty end),

    # Attachments summary (e.g. embedded MKV fonts / cover art)
    (if ($attach | length) > 0 then
      "",
      kv("Attachments"; "\($attach | length) embedded (fonts/cover art)")
    else empty end),

    # Chapters
    (if ($chapters | length) > 0 then
      "",
      header("Chapters (\($chapters | length))"),
      ($chapters[:12][] |
        "  \(dim)\(.start_time | fmt_dur)\(reset)  \(.tags.title // "Chapter \(.id + 1)")"
      ),
      (if ($chapters | length) > 12 then
        "  \(dim)... (+\(($chapters | length) - 12) more)\(reset)"
      else empty end)
    else empty end),

    # Extra container tags (excluding title & noisy Matroska stats)
    (
      ($f.tags // {}) | to_entries |
      map(select(
        (.key | ascii_downcase | IN("title", "encoder") | not) and
        (.key | startswith("_STATISTICS") | not) and
        (.value | tostring | length > 0) and
        (.value | tostring | length <= 120)
      )) |
      if length > 0 then
        "",
        header("Tags"),
        (.[:8][] | kv(.key; .value))
      else empty end
    )
  ] | join("\n")
'
