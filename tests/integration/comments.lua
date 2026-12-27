vim.opt.rtp:prepend(".")
local ts = vim.treesitter
local text = "TODO: FIXME #123 https://example.com"
local parser = assert(ts.get_string_parser(text, "comment"))
local query = assert(ts.query.get("comment", "highlights"))
local matches = {}
for id, node, metadata in query:iter_captures(parser:parse()[1]:root(), text) do
	if tonumber(metadata.priority) == 150 then
		matches[query.captures[id]] = ts.get_node_text(node, text)
	end
end
assert(matches["comment.todo"] == "TODO")
assert(matches["comment.error"] == "FIXME")
assert(matches.number == "#123")
assert(matches["string.special.url"] == "https://example.com")
