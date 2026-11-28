package pacemaker_test

import (
	"fmt"
	"testing"

	"github.com/the-1aw/pacemaker"
)

func TestPlaceholder(t *testing.T) {
	if got, want := pacemaker.Placeholder(), "pacemaker"; got != want {
		t.Errorf("Placeholder() = %q, want %q", got, want)
	}
}

func ExamplePlaceholder() {
	fmt.Println(pacemaker.Placeholder())
	// Output: pacemaker
}
