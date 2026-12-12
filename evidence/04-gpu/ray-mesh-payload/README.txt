J704 GPU ray-query and mesh-shader payloads, 2026-12-12
=======================================================

Environment: Apple M5 (G17G C0), kernel 7.3.0-j704-s2rtest
(main ff4104ce635e6a00b6c835c743b99194a16458d0 + #3791), Mesa
26.3.0-devel (git-d1c183b2c3), Borealis Vulkan driver.

These are minimal payloads, not a CTS run or a performance test.

Ray query (VK_KHR_ray_query + VK_KHR_acceleration_structure)
------------------------------------------------------------
- Build a BLAS with one triangle and a TLAS with one identity instance.
- Dispatch one compute invocation. The shader casts a ray from (0,0,0)
  toward (0,0,-1), terminates on the first hit, and writes 1 only when the
  committed intersection type is a triangle.

  $ glslangValidator -V --target-env vulkan1.2 ray.comp -o ray.comp.spv
  $ cc -O2 -w ray_query.c -o ray_query -lvulkan
  $ ./ray_query
  device: Apple M5 (G17G C0)
  blas size=1543 scratch=488
  ray_query_result=1 (PASS)

Mesh shader (VK_EXT_mesh_shader)
---------------------------------
- Create a 64x64 R8G8B8A8_UNORM render target, a mesh+fragment graphics
  pipeline, and draw one mesh task group. The mesh shader emits one triangle
  covering the target; the fragment shader writes red.
- Read back the color buffer and check that red is 255 and green is 0.

  $ glslangValidator -V --target-env vulkan1.2 mesh.mesh -o mesh.mesh.spv
  $ glslangValidator -V --target-env vulkan1.2 mesh.frag -o mesh.frag.spv
  $ cc -O2 -w mesh.c -o mesh -lvulkan
  $ ./mesh
  device: Apple M5 (G17G C0)
  meshShader=1 taskShader=1
  mesh_pixel_max_rgb=255,0,0 (PASS)

Limitations:
- No Vulkan validation layers were enabled.
- Ray query: one triangle, one hit, one invocation.
- Mesh shader: one triangle, one 64x64 target, no task shader.
- The payloads prove the advertised features execute on this driver; they
  are not a conformance, stress or real-workload qualification.
