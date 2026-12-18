# Figma access

For Figma designs, use only the `figma` tool on the `executor` MCP server with the SuppCo
account `acc_8180d6cd-7582-4aec-a9d0-21da4a4ff2f9`. Use this route even if another skill names Figma
tools from a different server. Do not use Figma Console MCP (`figma-console-mcp.southleft.com` or
`FIGMA_CONSOLE_MCP_PAT`), Figma Dev Mode or the official Figma MCP, or direct Figma REST calls
with a PAT, even if available.

Call `executor` → `figma` with `{}` to discover operations. Read the referenced nodes with
`files.getFileNodes`, for example:

```json
{
  "operation": "files.getFileNodes",
  "input": {
    "accountId": "acc_8180d6cd-7582-4aec-a9d0-21da4a4ff2f9",
    "input": {
      "path": { "file_key": "<file key>" },
      "query": { "ids": "<comma-separated node IDs, e.g. 12:34>" }
    }
  }
}
```

Use `files.getFile` for file context and `files.getImages` to export frames for visual comparison.
App screenshots are still evidence; screenshots attached to the task are not substitutes for a
referenced Figma design.

If access fails, check the server, account, file key, and node IDs, then retry once. If it still
fails, report the exact operation and error to the requester as a blocker and stop the
design-dependent work. Do not declare Figma unavailable, skip design checks, or mark those items
complete.
