#+test

package rustic

import "core:testing"

@(test)
map_err_maps_error_variant :: proc(t: ^testing.T) {
	res: Result(int, string) = err("failure")
	mapped := map_err(res, proc(value: string) -> int {
		return len(value)
	})

	switch value in mapped {
	case Err(int):
		testing.expect(t, value.value == 7)
	case Ok(int):
		testing.fail(t)
	}
}

@(test)
map_err_preserves_ok_variant :: proc(t: ^testing.T) {
	res: Result(int, string) = ok(42)
	mapped := map_err(res, proc(value: string) -> int {
		return len(value)
	})

	switch value in mapped {
	case Ok(int):
		testing.expect(t, value.value == 42)
	case Err(int):
		testing.fail(t)
	}
}
