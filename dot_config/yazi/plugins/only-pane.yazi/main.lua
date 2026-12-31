--- @since 26.8.15
--- @sync entry

local PANE = { parent = 1, current = 2, preview = 3 }

local function get()
	local r = rt.mgr.ratio
	return { r[1], r[2], r[3] }
end

local function eq(a, b)
	return a[1] == b[1] and a[2] == b[2] and a[3] == b[3]
end

local function set(r)
	rt.mgr.ratio = r
	ya.emit("app:resize", {})
end

--- `only <parent|current|preview>`: show just that pane, or restore the layout
--- it replaced if that pane is already the only one shown. Switching straight
--- to another pane keeps the same layout to restore.
--- @param st { set?: table, saved?: table, only?: integer }
local function entry(st, job)
	job = type(job) == "string" and { args = { job } } or job
	local i = assert(PANE[job.args[1]], "usage: only <parent|current|preview>")

	local r = get()
	-- A layout other than the one this plugin set is the user's own, and is
	-- what a restore returns to.
	if not st.set or not eq(r, st.set) then
		st.saved = r
	end

	if st.only == i and eq(r, st.set or {}) then
		r, st.set, st.only = st.saved, nil, nil
	else
		local only = { 0, 0, 0 }
		only[i] = st.saved[i]
		r, st.set, st.only = only, only, i
	end

	set(r)
end

return { entry = entry }
