// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Source lists of the vendored libjxl decoder build (read by build.zig only)
// Flo: libjxl decoder .cc files > highway .cc > brotli decoder .c > skcms
// I/O: paths under vd-vend-deps/libjxl-0111
// ===================================================================
pub const JXL = [_][]const u8{
"src/lib/jxl/ac_strategy.cc", "src/lib/jxl/alpha.cc", "src/lib/jxl/ans_common.cc", "src/lib/jxl/blending.cc", "src/lib/jxl/chroma_from_luma.cc", "src/lib/jxl/cms/jxl_cms.cc", "src/lib/jxl/coeff_order.cc", 
"src/lib/jxl/color_encoding_internal.cc", "src/lib/jxl/compressed_dc.cc", "src/lib/jxl/convolve_separable5.cc", "src/lib/jxl/convolve_slow.cc", "src/lib/jxl/convolve_symmetric3.cc", "src/lib/jxl/convolve_symmetric5.cc", 
"src/lib/jxl/dct_scales.cc", "src/lib/jxl/dec_ans.cc", "src/lib/jxl/dec_cache.cc", "src/lib/jxl/dec_context_map.cc", "src/lib/jxl/dec_external_image.cc", "src/lib/jxl/dec_frame.cc", "src/lib/jxl/dec_group.cc", 
"src/lib/jxl/dec_group_border.cc", "src/lib/jxl/dec_huffman.cc", "src/lib/jxl/dec_modular.cc", "src/lib/jxl/dec_noise.cc", "src/lib/jxl/dec_patch_dictionary.cc", "src/lib/jxl/dec_xyb.cc", "src/lib/jxl/decode.cc", 
"src/lib/jxl/entropy_coder.cc", "src/lib/jxl/epf.cc", "src/lib/jxl/fields.cc", "src/lib/jxl/frame_header.cc", "src/lib/jxl/headers.cc", "src/lib/jxl/huffman_table.cc", "src/lib/jxl/icc_codec.cc", 
"src/lib/jxl/icc_codec_common.cc", "src/lib/jxl/image.cc", "src/lib/jxl/image_bundle.cc", "src/lib/jxl/image_metadata.cc", "src/lib/jxl/image_ops.cc", "src/lib/jxl/loop_filter.cc", "src/lib/jxl/luminance.cc", 
"src/lib/jxl/memory_manager_internal.cc", "src/lib/jxl/modular/encoding/dec_ma.cc", "src/lib/jxl/modular/encoding/encoding.cc", "src/lib/jxl/modular/modular_image.cc", "src/lib/jxl/modular/transform/palette.cc", 
"src/lib/jxl/modular/transform/rct.cc", "src/lib/jxl/modular/transform/squeeze.cc", "src/lib/jxl/modular/transform/transform.cc", "src/lib/jxl/opsin_params.cc", "src/lib/jxl/passes_state.cc", "src/lib/jxl/quant_weights.cc", 
"src/lib/jxl/quantizer.cc", "src/lib/jxl/render_pipeline/low_memory_render_pipeline.cc", "src/lib/jxl/render_pipeline/render_pipeline.cc", "src/lib/jxl/render_pipeline/simple_render_pipeline.cc", 
"src/lib/jxl/render_pipeline/stage_blending.cc", "src/lib/jxl/render_pipeline/stage_chroma_upsampling.cc", "src/lib/jxl/render_pipeline/stage_cms.cc", "src/lib/jxl/render_pipeline/stage_epf.cc", 
"src/lib/jxl/render_pipeline/stage_from_linear.cc", "src/lib/jxl/render_pipeline/stage_gaborish.cc", "src/lib/jxl/render_pipeline/stage_noise.cc", "src/lib/jxl/render_pipeline/stage_patches.cc", 
"src/lib/jxl/render_pipeline/stage_splines.cc", "src/lib/jxl/render_pipeline/stage_spot.cc", "src/lib/jxl/render_pipeline/stage_to_linear.cc", "src/lib/jxl/render_pipeline/stage_tone_mapping.cc", 
"src/lib/jxl/render_pipeline/stage_upsampling.cc", "src/lib/jxl/render_pipeline/stage_write.cc", "src/lib/jxl/render_pipeline/stage_xyb.cc", "src/lib/jxl/render_pipeline/stage_ycbcr.cc", "src/lib/jxl/simd_util.cc", 
"src/lib/jxl/splines.cc", "src/lib/jxl/toc.cc",
"src/third_party/skcms/skcms.cc", "src/third_party/highway/hwy/abort.cc", "src/third_party/highway/hwy/aligned_allocator.cc", "src/third_party/highway/hwy/per_target.cc", "src/third_party/highway/hwy/print.cc", "src/third_party/highway/hwy/targets.cc", "src/third_party/highway/hwy/timer.cc" };
pub const BRO = [_][]const u8{ "src/third_party/brotli/c/common/constants.c", "src/third_party/brotli/c/common/context.c", "src/third_party/brotli/c/common/dictionary.c", "src/third_party/brotli/c/common/platform.c", "src/third_party/brotli/c/common/shared_dictionary.c", "src/third_party/brotli/c/common/transform.c", "src/third_party/brotli/c/dec/bit_reader.c", "src/third_party/brotli/c/dec/decode.c", "src/third_party/brotli/c/dec/huffman.c", "src/third_party/brotli/c/dec/state.c" };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
