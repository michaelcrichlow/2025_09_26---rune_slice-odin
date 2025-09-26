package test

import "core:fmt"
import "core:mem"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:math"
import "core:sys/windows"
import "core:time"
import "core:unicode"
import p_str "python_string_functions"
import p_list "python_list_functions"
import p_int "python_int_functions"
import p_float "python_float_functions"
import p_heap "python_heap_functions"
print :: fmt.println
printf :: fmt.printf

DEBUG_MODE :: true

main :: proc() {

    when DEBUG_MODE {
        // tracking allocator
        track: mem.Tracking_Allocator
        mem.tracking_allocator_init(&track, context.allocator)
        context.allocator = mem.tracking_allocator(&track)

        defer {
            if len(track.allocation_map) > 0 {
                fmt.eprintf(
                    "=== %v allocations not freed: context.allocator ===\n",
                    len(track.allocation_map),
                )
                for _, entry in track.allocation_map {
                    fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
                }
            }
            if len(track.bad_free_array) > 0 {
                fmt.eprintf(
                    "=== %v incorrect frees: context.allocator ===\n",
                    len(track.bad_free_array),
                )
                for entry in track.bad_free_array {
                    fmt.eprintf("- %p @ %v\n", entry.memory, entry.location)
                }
            }
            mem.tracking_allocator_destroy(&track)
        }

        // tracking temp_allocator
        track_temp: mem.Tracking_Allocator
        mem.tracking_allocator_init(&track_temp, context.temp_allocator)
        context.temp_allocator = mem.tracking_allocator(&track_temp)

        defer {
            if len(track_temp.allocation_map) > 0 {
                fmt.eprintf(
                    "=== %v allocations not freed: context.temp_allocator ===\n",
                    len(track_temp.allocation_map),
                )
                for _, entry in track_temp.allocation_map {
                    fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
                }
            }
            if len(track_temp.bad_free_array) > 0 {
                fmt.eprintf(
                    "=== %v incorrect frees: context.temp_allocator ===\n",
                    len(track_temp.bad_free_array),
                )
                for entry in track_temp.bad_free_array {
                    fmt.eprintf("- %p @ %v\n", entry.memory, entry.location)
                }
            }
            mem.tracking_allocator_destroy(&track_temp)
        }
    }

    // main work
    print("Hello from Odin!")
    windows.SetConsoleOutputCP(windows.CODEPAGE.UTF8)
    start: time.Time = time.now()

    // code goes here
    // a_list := [?]int{1, 2, 3, 4, 5}
    // b_list := a_list[:]

    // print(a_list)
    // print(b_list)

    // print(id(&a_list))
    // print(id(&b_list))
    // print("")

    // b_list[0] = 100
    // a_list[2] = 75

    // print(a_list)
    // print(b_list)

    // print(id(&a_list))
    // print(id(&b_list))

    // the_list := make([dynamic]int)
    // defer delete(the_list)
    
    // append(&the_list, 1)
    // print(the_list)

    // p_list.insert(&the_list, 0, 2)
    // print(the_list)
    // print(bin2(119, 32, separate_bytes = true))

    // str := "小猫咪"

    // for r in str {
    //     fmt.println(r)
    // }

    // print(strings.rune_count("小猫咪"))
    // str := "小猫咪"
    // sub_str, _ := strings.substring_from(str, 1)
    // fmt.println(sub_str) // 猫咪

    // str := "小猫咪"
    str := "hello"
    // print(rune_count(str))
    // print(rune_slice(str, 0, 1))

    // print(len_runes(str))
    // print(len(str))
    // for val in str {
    //     print(val)
    // }

    // print(rune_slice(str, 2, 800))
    fmt.println(rune_slice("hello world", 2, 10)) // "hello"
    fmt.println(rune_slice("héllö", 1, 4))       // "éll"
    fmt.println(rune_slice("abc", 2, 5))         // "c"
    fmt.println(rune_slice("abc", 5, 2))         // ""
    fmt.println(rune_slice("小猫咪", 0, 2))       // "小猫"
    fmt.println(rune_slice("abc", 200))     // ""


    // str[2:5]


    // print(strings.substring("小猫咪", 0, 5))


    elapsed: time.Duration = time.since(start)
    print("Odin took:", elapsed)

    // free_all(context.temp_allocator)
}

rune_slice :: proc(s: string, rune_start: int, rune_end: int = INT_MAX) -> string {
	if rune_start < 0 || rune_end < 0 || rune_end < rune_start {
		return ""
	}

    N := len_runes(s)

    _rune_start := rune_start
    if _rune_start > N {
        _rune_start = N
    }

    _rune_end := rune_end
    if _rune_end > N {
        _rune_end = N
    }

    if _rune_start == N && _rune_end == N { return "" }

	return my_internal_substring(s, _rune_start, _rune_end)
}


my_internal_substring :: proc(s: string, rune_start: int, rune_end: int) -> (sub: string) {
	sub = s
	ok  := true

	rune_i := 0

	if rune_start > 0 {
		ok = false
		for _, i in sub {
			if rune_start == rune_i {
				ok = true
				sub = sub[i:]
				break
			}
			rune_i += 1
		}
		if !ok { return "" }
	}

	if rune_end >= rune_start {
		ok = false
		for _, i in sub {
			if rune_end == rune_i {
				ok = true
				sub = sub[:i]
				break
			}
			rune_i += 1
		}

		if rune_end == rune_i {
			ok = true
		}

        if !ok { return "" }
	}

	return sub
}
