package realmledger

import (
	"errors"
	"strconv"
	"strings"
)

type notice struct {
	version string
	path    string
	source  string
	note    string
}

type project struct {
	name    string
	owner   address
	retired bool
	notices []notice
}

var projects []project

const baseURL = "/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger"

func validText(s string, max int) bool {
	if len(s) == 0 || len(s) > max {
		return false
	}
	for _, c := range s {
		if c < 32 || c > 126 || c == '`' {
			return false
		}
	}
	return strings.TrimSpace(s) != ""
}

func Register(cur realm, name string) (int, error) {
	if !cur.Previous().IsUserCall() {
		return 0, errors.New("direct user call required")
	}
	if !validText(name, 80) || len(projects) >= 500 {
		return 0, errors.New("invalid name or registry full")
	}
	owner := cur.Previous().Address()
	for _, p := range projects {
		if p.owner == owner && p.name == name {
			return 0, errors.New("project already registered by this address")
		}
	}
	projects = append(projects, project{name: name, owner: owner})
	return len(projects), nil
}

func Publish(cur realm, id int, version, path, source, note string) error {
	if !cur.Previous().IsUserCall() || id < 1 || id > len(projects) {
		return errors.New("invalid project or caller")
	}
	p := &projects[id-1]
	if p.owner != cur.Previous().Address() || p.retired {
		return errors.New("not the active project owner")
	}
	if len(p.notices) >= 50 || !validText(version, 40) || !validText(path, 160) || !strings.HasPrefix(path, "gno.land/r/") || !validText(source, 200) || !strings.HasPrefix(source, "https://") || !validText(note, 280) {
		return errors.New("invalid notice or project is full")
	}
	for _, n := range p.notices {
		if n.version == version {
			return errors.New("version already published")
		}
	}
	p.notices = append(p.notices, notice{version: version, path: path, source: source, note: note})
	return nil
}

func Retire(cur realm, id int) error {
	if !cur.Previous().IsUserCall() || id < 1 || id > len(projects) {
		return errors.New("invalid project or caller")
	}
	p := &projects[id-1]
	if p.owner != cur.Previous().Address() || p.retired {
		return errors.New("not the active project owner")
	}
	p.retired = true
	return nil
}

func Render(path string) string {
	header := "# Realm Ledger\n\nPublisher claims are self-reported, not verified. Check addresses and code before trusting a notice.\n\n"
	if strings.HasPrefix(path, "project/") {
		id, err := strconv.Atoi(strings.TrimPrefix(path, "project/"))
		if err != nil || id < 1 || id > len(projects) {
			return header + "Project not found."
		}
		p := projects[id-1]
		out := header + "## `" + p.name + "`\n\nPublisher: `" + p.owner.String() + "`\n\n"
		if p.retired {
			out += "**Retired:** no further notices can be published.\n\n"
		}
		if len(p.notices) == 0 {
			return out + "No notices yet."
		}
		for i := len(p.notices) - 1; i >= 0; i-- {
			n := p.notices[i]
			out += "### `" + n.version + "`\n\nRealm: `" + n.path + "`\n\nSource: `" + n.source + "`\n\nNote: `" + n.note + "`\n\n"
		}
		return out
	}
	page := 0
	if path != "" {
		var err error
		page, err = strconv.Atoi(path)
		if err != nil || page < 0 || page > 49 {
			return header + "Page not found."
		}
	}
	out := header + "Projects, 10 per page.\n\n"
	start := page * 10
	for i := start; i < len(projects) && i < start+10; i++ {
		p := projects[i]
		id := strconv.Itoa(i + 1)
		out += "- [Project " + id + "](" + baseURL + ":project/" + id + ") `" + p.name + "` by `" + p.owner.String() + "`"
		if p.retired {
			out += " (retired)"
		}
		out += "\n"
	}
	if page > 0 {
		out += "\n[Previous page](" + baseURL + ":" + strconv.Itoa(page-1) + ") "
	}
	if start+10 < len(projects) {
		out += "\n[Next page](" + baseURL + ":" + strconv.Itoa(page+1) + ")"
	}
	return out
}
