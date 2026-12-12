#+test

package stack_tracking_allocator

import "core:mem"
import "core:strings"
import "core:testing"

@(test)
test_allocation_stack_trace :: proc(t: ^testing.T) {
	track: Stack_Tracking_Allocator
	stack_tracking_allocator_init(&track, context.allocator)
	defer stack_tracking_allocator_destroy(&track)

	allocator := stack_tracking_allocator(&track)
	ptr, err := mem.alloc(32, allocator = allocator)
	if !testing.expect(t, err == nil, "Allocation should succeed") {
		return
	}
	defer mem.free(ptr, allocator)

	entry, ok := track.allocation_map[ptr]
	if !testing.expect(t, ok, "Allocation should be tracked") {
		return
	}
	testing.expect(t, entry.stack_trace.len > 0, "Allocation should have a stack trace")
	text := format_stack_trace(&track, {})
	defer delete(text, track.internal_alloc)
	testing.expect(t, strings.contains(text, "Stack Trace"), "Formatted trace should remain valid")
}

@(test)
test_bad_free_trace :: proc(t: ^testing.T) {
	track: Stack_Tracking_Allocator
	stack_tracking_allocator_init(&track, context.allocator)
	defer stack_tracking_allocator_destroy(&track)
	track.bad_free_callback = stack_tracking_allocator_bad_free_callback_add_to_array

	untracked: int
	err := mem.free(&untracked, stack_tracking_allocator(&track))
	testing.expect(t, err == nil, "Bad free callback should handle the pointer")
	if testing.expect(t, len(track.bad_free_array) == 1, "Bad free should be recorded") {
		testing.expect(
			t,
			track.bad_free_array[0].stack_trace.len > 0,
			"Bad free should have a stack trace",
		)
	}
}
