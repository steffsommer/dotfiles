#!/bin/bash

jq -r '
  .model.display_name as $model |
  .effort.level as $effort |
  .context_window as $ctx |
  .rate_limits.five_hour as $five |
  "[✦ \($model)] [⚡ \($effort // "-")] [◈ \((($ctx.total_input_tokens // 0) / 1000 * 10 | round) / 10)k/\((($ctx.context_window_size // 0) / 1000000 * 10 | round) / 10)M \(($ctx.used_percentage // 0) | round)%] [⏱ 5h \(if ($five.used_percentage | type) == "number" then ($five.used_percentage | round) else "-" end)%]"
'
