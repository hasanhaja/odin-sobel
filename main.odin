package main

import "core:fmt"
import "core:strings"

import stb "vendor:stb/image"

to_gray_pixel :: proc(r, g, b: u8) -> u8 {
  result := 0.3 * f32(r) + 0.59 * f32(g) + 0.11 * f32(b)
  return u8(result)
} 

to_gray_image :: proc(in_path, out_path: string) {
  // Read image
  x, y, channels: i32
  in_path_cstring := strings.clone_to_cstring(in_path)
  defer delete(in_path_cstring)

  // Documentation of how the image is laid out in memory: https://github.com/nothings/stb/blob/master/stb_image.h
  img_ptr := stb.load(in_path_cstring, &x, &y, &channels, 0)
  defer stb.image_free(img_ptr)

  assert(channels == 3, "Expected 3 channels")

  // Process image
  image_size := x * y * channels
  img := cast([]u8) img_ptr[:image_size]

  out_channels: i32 = 1
  out_data := make([]u8, x * y * out_channels)
  defer delete(out_data)

  offset := cast(int) channels

  i := 0
  j := 0
  for i < len(img) {
    r, g, b := img[i], img[i+1], img[i+2] 
    out_data[j] = to_gray_pixel(r, g, b)
    i += offset
    j += 1
  }

  // Write image
  out_path_cstring := strings.clone_to_cstring(out_path)
  defer delete(out_path_cstring)

  result := stb.write_jpg(out_path_cstring, x, y, out_channels, raw_data(out_data), 90)
  if result != 1 {
    fmt.printfln("Could not write image")
  }
}

main :: proc() {
  to_gray_image("cat.jpg", "cat_gray.jpg")
}
