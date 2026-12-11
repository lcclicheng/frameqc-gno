package frameqc

import (
	"strings"
	"testing"
)

const (
	author = "g1author000000000000000000000000000000"
	revA   = "g1reva00000000000000000000000000000000"
	revB   = "g1revb00000000000000000000000000000000"
	revC   = "g1revc00000000000000000000000000000000"
	now0   = int64(1_800_000_000)
	hashA  = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
	hashB  = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
	hashC  = "cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"
)

func reset() {
	works = nil
	byHash = map[string]int{}
}

func panics(fn func()) (did bool) {
	defer func() { did = recover() != nil }()
	fn()
	return false
}

func TestRegisterWorkValidation(t *testing.T) {
	reset()
	id := registerWork(author, "  Neon Alley Chase  ", strings.ToUpper(hashA), "https://example.com/a.mp4", now0)
	if id != 0 {
		t.Fatalf("first work id = %d, want 0", id)
	}
	if works[0].Title != "Neon Alley Chase" {
		t.Fatalf("title not trimmed: %q", works[0].Title)
	}
	if works[0].ContentHash != hashA {
		t.Fatalf("hash not normalized to lowercase: %q", works[0].ContentHash)
	}
	if got := WorkIDByHash(hashA); got != 0 {
		t.Fatalf("WorkIDByHash = %d, want 0", got)
	}
	if got := WorkIDByHash(hashB); got != -1 {
		t.Fatalf("WorkIDByHash unknown = %d, want -1", got)
	}
	if !panics(func() { registerWork(revA, "Copycat", hashA, "", now0) }) {
		t.Fatal("duplicate content hash accepted")
	}
	if !panics(func() { registerWork(author, "", hashB, "", now0) }) {
		t.Fatal("empty title accepted")
	}
	if !panics(func() { registerWork(author, "x", "not-hex-at-all-not-hex-at-all-zz", "", now0) }) {
		t.Fatal("non-hex hash accepted")
	}
	if !panics(func() { registerWork(author, "x", "abcd", "", now0) }) {
		t.Fatal("too-short hash accepted")
	}
	if !panics(func() { registerWork(author, "x", hashB, "ftp://example.com/a.mp4", now0) }) {
		t.Fatal("non-http uri accepted")
	}
	// Markdown-breaking characters are stripped from titles.
	id2 := registerWork(author, "Bad|Title\nNext `code`", hashB, "", now0)
	if strings.Contains(works[id2].Title, "|") || strings.Contains(works[id2].Title, "\n") {
		t.Fatalf("title not sanitized: %q", works[id2].Title)
	}
}

func TestReviewRules(t *testing.T) {
	reset()
	id := registerWork(author, "Work A", hashA, "", now0)
	if !panics(func() { reviewWork(author, id, 90, 90, 90, 90, now0) }) {
		t.Fatal("author reviewing own work accepted")
	}
	if !panics(func() { reviewWork(revA, id, 101, 90, 90, 90, now0) }) {
		t.Fatal("score above 100 accepted")
	}
	if !panics(func() { reviewWork(revA, id, 90, -1, 90, 90, now0) }) {
		t.Fatal("negative score accepted")
	}
	if !panics(func() { reviewWork(revA, 99, 90, 90, 90, 90, now0) }) {
		t.Fatal("review of unknown work accepted")
	}
	reviewWork(revA, id, 80, 90, 70, 60, now0)
	if !panics(func() { reviewWork(revA, id, 100, 100, 100, 100, now0) }) {
		t.Fatal("duplicate review accepted")
	}
	// Boundary scores 0 and 100 are valid.
	reviewWork(revB, id, 0, 100, 100, 0, now0)
	if len(works[id].Reviews) != 2 {
		t.Fatalf("review count = %d, want 2", len(works[id].Reviews))
	}
}

func TestAveragesAndOverall(t *testing.T) {
	reset()
	id := registerWork(author, "Work A", hashA, "", now0)
	reviewWork(revA, id, 80, 90, 70, 60, now0)
	reviewWork(revB, id, 100, 70, 90, 80, now0)
	// Averages: composition 90, color 80, lighting 80, motion 70.
	// Overall = (90+80+80+70)/4 = 80.00.
	reviews, comp, color, light, motion, overall, found := Scores(id)
	if !found || reviews != 2 {
		t.Fatalf("Scores reviews=%d found=%v", reviews, found)
	}
	if comp != 9000 || color != 8000 || light != 8000 || motion != 7000 {
		t.Fatalf("dimension averages x100 = %d/%d/%d/%d", comp, color, light, motion)
	}
	if overall != 8000 {
		t.Fatalf("overall x100 = %d, want 8000", overall)
	}
	if got := formatAvg(overall); got != "80.00" {
		t.Fatalf("formatAvg(8000) = %q", got)
	}
	if got := formatAvg(8750); got != "87.50" {
		t.Fatalf("formatAvg(8750) = %q", got)
	}
	if got := formatAvg(5); got != "0.05" {
		t.Fatalf("formatAvg(5) = %q", got)
	}
	// Unreviewed work scores are zero, unknown work is not found.
	id2 := registerWork(author, "Work B", hashB, "", now0)
	if _, _, _, _, _, o, f := Scores(id2); !f || o != 0 {
		t.Fatalf("unreviewed Scores overall=%d found=%v", o, f)
	}
	if _, _, _, _, _, _, f := Scores(99); f {
		t.Fatal("Scores(99) reported found")
	}
}

func TestLeaderboardOrder(t *testing.T) {
	reset()
	low := registerWork(author, "Low", hashA, "", now0)
	high := registerWork(author, "High", hashB, "", now0)
	unreviewed := registerWork(author, "Fresh", hashC, "", now0)
	reviewWork(revA, low, 50, 50, 50, 50, now0)
	reviewWork(revA, high, 90, 90, 90, 90, now0)
	ids := rankedIDs()
	if len(ids) != 3 || ids[0] != high || ids[1] != low || ids[2] != unreviewed {
		t.Fatalf("rankedIDs = %v, want [high low unreviewed]", ids)
	}
	// Tie on overall: more reviews ranks first.
	reviewWork(revB, low, 50, 50, 50, 50, now0)  // low: 2 reviews, still 50
	reviewWork(revC, high, 10, 10, 10, 10, now0) // high: 2 reviews, now 50
	ids = rankedIDs()
	if ids[0] != low || ids[1] != high {
		// Both overall 50 with 2 reviews: earlier registration (low) wins.
		t.Fatalf("tie-break rankedIDs = %v, want low before high", ids)
	}
}

func TestRender(t *testing.T) {
	reset()
	if !strings.Contains(Render(""), "No works registered yet") {
		t.Fatal("empty leaderboard render missing placeholder")
	}
	id := registerWork(author, "Neon Alley Chase", hashA, "https://example.com/a.mp4", now0)
	reviewWork(revA, id, 80, 90, 70, 60, now0)
	idx := Render("")
	for _, want := range []string{"# FrameQC", "## Leaderboard", "Neon Alley Chase", "75.00"} {
		if !strings.Contains(idx, want) {
			t.Fatalf("index render missing %q:\n%s", want, idx)
		}
	}
	page := Render("0")
	for _, want := range []string{"Neon Alley Chase", hashA, "## Scores (1 reviews)", "Composition", "## Individual reviews"} {
		if !strings.Contains(page, want) {
			t.Fatalf("work render missing %q:\n%s", want, page)
		}
	}
	if !strings.Contains(Render("99"), "No such work") {
		t.Fatal("unknown work render broken")
	}
	if !strings.Contains(Render("nonsense"), "No such work") {
		t.Fatal("garbage path render broken")
	}
	title, auth, hash, _, _, rc, found := GetWork(id)
	if !found || title != "Neon Alley Chase" || auth != author || hash != hashA || rc != 1 {
		t.Fatalf("GetWork = %q %q %q rc=%d found=%v", title, auth, hash, rc, found)
	}
	if WorkCount() != 1 {
		t.Fatalf("WorkCount = %d, want 1", WorkCount())
	}
}
