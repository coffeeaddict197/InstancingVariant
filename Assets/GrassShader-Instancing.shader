Shader "CustomShader/GrassShaderInstanced"
    {
        Properties
        {
            _WindMovement("WindMovement", Float) = 1
            [NoScaleOffset]_Texture2D("Texture2D", 2D) = "white" {}
            [HideInInspector]_QueueOffset("_QueueOffset", Float) = 0
            [HideInInspector]_QueueControl("_QueueControl", Float) = -1
            [HideInInspector][NoScaleOffset]unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
            [HideInInspector][NoScaleOffset]unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
            [HideInInspector][NoScaleOffset]unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}
        }
        SubShader
        {
            Tags
            {
                "RenderPipeline"="UniversalPipeline"
                "RenderType"="Opaque"
                "UniversalMaterialType" = "Unlit"
                "Queue"="Geometry"
                "DisableBatching"="False"
                "ShaderGraphShader"="true"
                "ShaderGraphTargetId"="UniversalUnlitSubTarget"
            }
            Pass
            {
                Name "Universal Forward"
                Tags
                {
                    // LightMode: <None>
                }
            
            // Render State
            Cull Back
                Blend One Zero
                ZTest LEqual
                ZWrite On
            
            // Debug
            // <None>
            
            // --------------------------------------------------
            // Pass
            
            HLSLPROGRAM
            
            // Pragmas
            #pragma target 2.0
                #pragma multi_compile_instancing
                #pragma multi_compile_fog
                #pragma instancing_options renderinglayer
                #pragma vertex vert
                #pragma fragment frag
            
            // Keywords
            #pragma multi_compile _ LIGHTMAP_ON
                #pragma multi_compile _ DIRLIGHTMAP_COMBINED
                #pragma multi_compile _ USE_LEGACY_LIGHTMAPS
                #pragma shader_feature _ _SAMPLE_GI
                #pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
                #pragma multi_compile_fragment _ DEBUG_DISPLAY
                #pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
            // GraphKeywords: <None>
            
            // Defines
            
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define GRAPH_VERTEX_USES_TIME_PARAMETERS_INPUT
            #define FEATURES_GRAPH_VERTEX_NORMAL_OUTPUT
            #define FEATURES_GRAPH_VERTEX_TANGENT_OUTPUT
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define FEATURES_GRAPH_VERTEX
            /* WARNING: $splice Could not find named fragment 'PassInstancing' */
            #define SHADERPASS SHADERPASS_UNLIT
                #define _FOG_FRAGMENT 1
            
            
            // custom interpolator pre-include
            /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
            
            // Includes
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
            
            // --------------------------------------------------
            // Structs and Packing
            
            // custom interpolators pre packing
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
            
            struct Attributes
                {
                     float3 positionOS : POSITION;
                     float3 normalOS : NORMAL;
                     float4 tangentOS : TANGENT;
                     float4 uv0 : TEXCOORD0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(ATTRIBUTES_NEED_INSTANCEID)
                     uint instanceID : INSTANCEID_SEMANTIC;
                    #endif
                };
                struct Varyings
                {
                     float4 positionCS : SV_POSITION;
                     float3 positionWS;
                     float3 normalWS;
                     float4 texCoord0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
                struct SurfaceDescriptionInputs
                {
                     float4 uv0;
                };
                struct VertexDescriptionInputs
                {
                     float3 ObjectSpaceNormal;
                     float3 ObjectSpaceTangent;
                     float3 ObjectSpacePosition;
                     float3 WorldSpacePosition;
                     float4 uv0;
                     float3 TimeParameters;
                };
                struct PackedVaryings
                {
                     float4 positionCS : SV_POSITION;
                     float4 texCoord0 : INTERP0;
                     float3 positionWS : INTERP1;
                     float3 normalWS : INTERP2;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
            
            PackedVaryings PackVaryings (Varyings input)
                {
                    PackedVaryings output;
                    ZERO_INITIALIZE(PackedVaryings, output);
                    output.positionCS = input.positionCS;
                    output.texCoord0.xyzw = input.texCoord0;
                    output.positionWS.xyz = input.positionWS;
                    output.normalWS.xyz = input.normalWS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
                Varyings UnpackVaryings (PackedVaryings input)
                {
                    Varyings output;
                    output.positionCS = input.positionCS;
                    output.texCoord0 = input.texCoord0.xyzw;
                    output.positionWS = input.positionWS.xyz;
                    output.normalWS = input.normalWS.xyz;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
            
            // --------------------------------------------------
            // Graph
            
            // Graph Properties
            //CBUFFER_START(UnityPerMaterial)
                float _WindMovement;
                float4 _Texture2D_TexelSize;
                UNITY_TEXTURE_STREAMING_DEBUG_VARS;
              //  CBUFFER_END
                
                
                // Object and Global properties
                SAMPLER(SamplerState_Linear_Repeat);
                TEXTURE2D(_Texture2D);
                SAMPLER(sampler_Texture2D);
            
            // Graph Includes
            #include_with_pragmas "Assets/Assets/Shader/CustomGrassInstanced.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
            
            // -- Property used by ScenePickingPass
            #ifdef SCENEPICKINGPASS
            float4 _SelectionID;
            #endif
            
            // -- Properties used by SceneSelectionPass
            #ifdef SCENESELECTIONPASS
            int _ObjectId;
            int _PassValue;
            #endif
            
            // Graph Functions
            
                void Unity_Combine_float(float R, float G, float B, float A, out float4 RGBA, out float3 RGB, out float2 RG)
                {
                    RGBA = float4(R, G, B, A);
                    RGB = float3(R, G, B);
                    RG = float2(R, G);
                }
                
                // unity-custom-func-begin
                void RunProcedural_float(float3 In, out float3 Out){
                    #pragma instancing_options procedural:ConfigureProcedural
                    Out = In;
                }
                // unity-custom-func-end
                
                void Unity_Add_float3(float3 A, float3 B, out float3 Out)
                {
                    Out = A + B;
                }
                
                void Unity_Multiply_float_float(float A, float B, out float Out)
                {
                    Out = A * B;
                }
                
                void Unity_TilingAndOffset_float(float2 UV, float2 Tiling, float2 Offset, out float2 Out)
                {
                    Out = UV * Tiling + Offset;
                }
                
                float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
                {
                    float2 i = floor(uv);
                    float2 f = frac(uv);
                    f = f * f * (3.0 - 2.0 * f);
                    uv = abs(frac(uv) - 0.5);
                    float2 c0 = i + float2(0.0, 0.0);
                    float2 c1 = i + float2(1.0, 0.0);
                    float2 c2 = i + float2(0.0, 1.0);
                    float2 c3 = i + float2(1.0, 1.0);
                    float r0; Hash_Tchou_2_1_float(c0, r0);
                    float r1; Hash_Tchou_2_1_float(c1, r1);
                    float r2; Hash_Tchou_2_1_float(c2, r2);
                    float r3; Hash_Tchou_2_1_float(c3, r3);
                    float bottomOfGrid = lerp(r0, r1, f.x);
                    float topOfGrid = lerp(r2, r3, f.x);
                    float t = lerp(bottomOfGrid, topOfGrid, f.y);
                    return t;
                }
                
                void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
                {
                    float freq, amp;
                    Out = 0.0f;
                    freq = pow(2.0, float(0));
                    amp = pow(0.5, float(3-0));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(1));
                    amp = pow(0.5, float(3-1));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(2));
                    amp = pow(0.5, float(3-2));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                }
                
                void Unity_Subtract_float(float A, float B, out float Out)
                {
                    Out = A - B;
                }
                
                void Unity_Add_float(float A, float B, out float Out)
                {
                    Out = A + B;
                }
                
                void Unity_Lerp_float3(float3 A, float3 B, float3 T, out float3 Out)
                {
                    Out = lerp(A, B, T);
                }
            
            // Custom interpolators pre vertex
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
            
            // Graph Vertex
            struct VertexDescription
                {
                    float3 Position;
                    float3 Normal;
                    float3 Tangent;
                };
                
                VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
                {
                    VertexDescription description = (VertexDescription)0;
                    float2 _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2;
                    ShaderGraphFunction_float(_ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2);
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[0];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[1];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_B_3_Float = 0;
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_A_4_Float = 0;
                    float4 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4;
                    float3 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3;
                    float2 _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2;
                    Unity_Combine_float(_Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float, float(0), _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float, float(0), _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4, _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3, _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2);
                    float3 _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3;
                    RunProcedural_float(IN.WorldSpacePosition, _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3);
                    float3 _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3;
                    Unity_Add_float3((_Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4.xyz), _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3, _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3);
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[0];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[1];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[2];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_A_4_Float = 0;
                    float _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float = _WindMovement;
                    float _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float;
                    Unity_Multiply_float_float(IN.TimeParameters.x, _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float, _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float);
                    float2 _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2;
                    Unity_TilingAndOffset_float((_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3.xy), float2 (1, 1), (_Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float.xx), _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2);
                    float _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float;
                    Unity_SimpleNoise_Deterministic_float(_TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2, float(5), _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float);
                    float _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float;
                    Unity_Subtract_float(_SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float, float(0.3), _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float);
                    float _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float;
                    Unity_Add_float(_Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float, _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float, _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float);
                    float4 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4;
                    float3 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3;
                    float2 _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2;
                    Unity_Combine_float(_Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float, float(0), _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4, _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3, _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2);
                    float4 _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4 = IN.uv0;
                    float _Split_f86eee75c94341269ed686eaa39b96a4_R_1_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[0];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[1];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_B_3_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[2];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_A_4_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[3];
                    float3 _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3;
                    Unity_Lerp_float3(_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3, (_Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4.xyz), (_Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float.xxx), _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3);
                    float3 _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3 = TransformWorldToObject(_Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3.xyz);
                    description.Position = _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    description.Normal = IN.ObjectSpaceNormal;
                    description.Tangent = IN.ObjectSpaceTangent;
                    return description;
                }
            
            // Custom interpolators, pre surface
            #ifdef FEATURES_GRAPH_VERTEX
            Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
            {
            return output;
            }
            #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
            #endif
            
            // Graph Pixel
            struct SurfaceDescription
                {
                    float3 BaseColor;
                };
                
                SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
                {
                    SurfaceDescription surface = (SurfaceDescription)0;
                    UnityTexture2D _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D = UnityBuildTexture2DStructNoScale(_Texture2D);
                    float4 _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4 = SAMPLE_TEXTURE2D(_Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.tex, _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.samplerstate, _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.GetTransformedUV(IN.uv0.xy) );
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_R_4_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.r;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_G_5_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.g;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_B_6_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.b;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_A_7_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.a;
                    surface.BaseColor = (_SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.xyz);
                    return surface;
                }
            
            // --------------------------------------------------
            // Build Graph Inputs
            #ifdef HAVE_VFX_MODIFICATION
            #define VFX_SRP_ATTRIBUTES Attributes
            #define VFX_SRP_VARYINGS Varyings
            #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
            #endif
            VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
                {
                    VertexDescriptionInputs output;
                    ZERO_INITIALIZE(VertexDescriptionInputs, output);
                
                    output.ObjectSpaceNormal =                          input.normalOS;
                    output.ObjectSpaceTangent =                         input.tangentOS.xyz;
                    output.ObjectSpacePosition =                        input.positionOS;
                    output.WorldSpacePosition =                         TransformObjectToWorld(input.positionOS);
                    output.uv0 =                                        input.uv0;
                    output.TimeParameters =                             _TimeParameters.xyz;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                
                    return output;
                }
                
            SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
                {
                    SurfaceDescriptionInputs output;
                    ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
                
                #ifdef HAVE_VFX_MODIFICATION
                #if VFX_USE_GRAPH_VALUES
                    uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
                    /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
                #endif
                    /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
                
                #endif
                
                    
                
                
                
                
                
                
                    #if UNITY_UV_STARTS_AT_TOP
                    #else
                    #endif
                
                
                    output.uv0 = input.texCoord0;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
                #else
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                #endif
                #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                
                        return output;
                }
                
            
            // --------------------------------------------------
            // Main
            
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/UnlitPass.hlsl"
            
            // --------------------------------------------------
            // Visual Effect Vertex Invocations
            #ifdef HAVE_VFX_MODIFICATION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
            #endif
            
            ENDHLSL
            }
            Pass
            {
                Name "DepthOnly"
                Tags
                {
                    "LightMode" = "DepthOnly"
                }
            
            // Render State
            Cull Back
                ZTest LEqual
                ZWrite On
                ColorMask R
            
            // Debug
            // <None>
            
            // --------------------------------------------------
            // Pass
            
            HLSLPROGRAM
            
            // Pragmas
            #pragma target 2.0
                #pragma multi_compile_instancing
                #pragma vertex vert
                #pragma fragment frag
            
            // Keywords
            // PassKeywords: <None>
            // GraphKeywords: <None>
            
            // Defines
            
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define GRAPH_VERTEX_USES_TIME_PARAMETERS_INPUT
            #define FEATURES_GRAPH_VERTEX_NORMAL_OUTPUT
            #define FEATURES_GRAPH_VERTEX_TANGENT_OUTPUT
            #define FEATURES_GRAPH_VERTEX
            /* WARNING: $splice Could not find named fragment 'PassInstancing' */
            #define SHADERPASS SHADERPASS_DEPTHONLY
            
            
            // custom interpolator pre-include
            /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
            
            // Includes
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
            
            // --------------------------------------------------
            // Structs and Packing
            
            // custom interpolators pre packing
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
            
            struct Attributes
                {
                     float3 positionOS : POSITION;
                     float3 normalOS : NORMAL;
                     float4 tangentOS : TANGENT;
                     float4 uv0 : TEXCOORD0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(ATTRIBUTES_NEED_INSTANCEID)
                     uint instanceID : INSTANCEID_SEMANTIC;
                    #endif
                };
                struct Varyings
                {
                     float4 positionCS : SV_POSITION;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
                struct SurfaceDescriptionInputs
                {
                };
                struct VertexDescriptionInputs
                {
                     float3 ObjectSpaceNormal;
                     float3 ObjectSpaceTangent;
                     float3 ObjectSpacePosition;
                     float3 WorldSpacePosition;
                     float4 uv0;
                     float3 TimeParameters;
                };
                struct PackedVaryings
                {
                     float4 positionCS : SV_POSITION;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
            
            PackedVaryings PackVaryings (Varyings input)
                {
                    PackedVaryings output;
                    ZERO_INITIALIZE(PackedVaryings, output);
                    output.positionCS = input.positionCS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
                Varyings UnpackVaryings (PackedVaryings input)
                {
                    Varyings output;
                    output.positionCS = input.positionCS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
            
            // --------------------------------------------------
            // Graph
            
            // Graph Properties
            CBUFFER_START(UnityPerMaterial)
                float _WindMovement;
                float4 _Texture2D_TexelSize;
                UNITY_TEXTURE_STREAMING_DEBUG_VARS;
                CBUFFER_END
                
                
                // Object and Global properties
                SAMPLER(SamplerState_Linear_Repeat);
                TEXTURE2D(_Texture2D);
                SAMPLER(sampler_Texture2D);
            
            // Graph Includes
            #include_with_pragmas "Assets/Assets/Shader/CustomGrassInstanced.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
            
            // -- Property used by ScenePickingPass
            #ifdef SCENEPICKINGPASS
            float4 _SelectionID;
            #endif
            
            // -- Properties used by SceneSelectionPass
            #ifdef SCENESELECTIONPASS
            int _ObjectId;
            int _PassValue;
            #endif
            
            // Graph Functions
            
                void Unity_Combine_float(float R, float G, float B, float A, out float4 RGBA, out float3 RGB, out float2 RG)
                {
                    RGBA = float4(R, G, B, A);
                    RGB = float3(R, G, B);
                    RG = float2(R, G);
                }
                
                // unity-custom-func-begin
                void RunProcedural_float(float3 In, out float3 Out){
                    #pragma instancing_options procedural:ConfigureProcedural
                    Out = In;
                }
                // unity-custom-func-end
                
                void Unity_Add_float3(float3 A, float3 B, out float3 Out)
                {
                    Out = A + B;
                }
                
                void Unity_Multiply_float_float(float A, float B, out float Out)
                {
                    Out = A * B;
                }
                
                void Unity_TilingAndOffset_float(float2 UV, float2 Tiling, float2 Offset, out float2 Out)
                {
                    Out = UV * Tiling + Offset;
                }
                
                float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
                {
                    float2 i = floor(uv);
                    float2 f = frac(uv);
                    f = f * f * (3.0 - 2.0 * f);
                    uv = abs(frac(uv) - 0.5);
                    float2 c0 = i + float2(0.0, 0.0);
                    float2 c1 = i + float2(1.0, 0.0);
                    float2 c2 = i + float2(0.0, 1.0);
                    float2 c3 = i + float2(1.0, 1.0);
                    float r0; Hash_Tchou_2_1_float(c0, r0);
                    float r1; Hash_Tchou_2_1_float(c1, r1);
                    float r2; Hash_Tchou_2_1_float(c2, r2);
                    float r3; Hash_Tchou_2_1_float(c3, r3);
                    float bottomOfGrid = lerp(r0, r1, f.x);
                    float topOfGrid = lerp(r2, r3, f.x);
                    float t = lerp(bottomOfGrid, topOfGrid, f.y);
                    return t;
                }
                
                void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
                {
                    float freq, amp;
                    Out = 0.0f;
                    freq = pow(2.0, float(0));
                    amp = pow(0.5, float(3-0));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(1));
                    amp = pow(0.5, float(3-1));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(2));
                    amp = pow(0.5, float(3-2));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                }
                
                void Unity_Subtract_float(float A, float B, out float Out)
                {
                    Out = A - B;
                }
                
                void Unity_Add_float(float A, float B, out float Out)
                {
                    Out = A + B;
                }
                
                void Unity_Lerp_float3(float3 A, float3 B, float3 T, out float3 Out)
                {
                    Out = lerp(A, B, T);
                }
            
            // Custom interpolators pre vertex
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
            
            // Graph Vertex
            struct VertexDescription
                {
                    float3 Position;
                    float3 Normal;
                    float3 Tangent;
                };
                
                VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
                {
                    VertexDescription description = (VertexDescription)0;
                    float2 _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2;
                    ShaderGraphFunction_float(_ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2);
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[0];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[1];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_B_3_Float = 0;
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_A_4_Float = 0;
                    float4 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4;
                    float3 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3;
                    float2 _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2;
                    Unity_Combine_float(_Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float, float(0), _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float, float(0), _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4, _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3, _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2);
                    float3 _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3;
                    RunProcedural_float(IN.WorldSpacePosition, _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3);
                    float3 _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3;
                    Unity_Add_float3((_Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4.xyz), _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3, _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3);
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[0];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[1];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[2];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_A_4_Float = 0;
                    float _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float = _WindMovement;
                    float _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float;
                    Unity_Multiply_float_float(IN.TimeParameters.x, _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float, _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float);
                    float2 _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2;
                    Unity_TilingAndOffset_float((_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3.xy), float2 (1, 1), (_Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float.xx), _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2);
                    float _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float;
                    Unity_SimpleNoise_Deterministic_float(_TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2, float(5), _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float);
                    float _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float;
                    Unity_Subtract_float(_SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float, float(0.3), _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float);
                    float _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float;
                    Unity_Add_float(_Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float, _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float, _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float);
                    float4 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4;
                    float3 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3;
                    float2 _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2;
                    Unity_Combine_float(_Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float, float(0), _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4, _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3, _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2);
                    float4 _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4 = IN.uv0;
                    float _Split_f86eee75c94341269ed686eaa39b96a4_R_1_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[0];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[1];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_B_3_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[2];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_A_4_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[3];
                    float3 _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3;
                    Unity_Lerp_float3(_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3, (_Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4.xyz), (_Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float.xxx), _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3);
                    float3 _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3 = TransformWorldToObject(_Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3.xyz);
                    description.Position = _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    description.Normal = IN.ObjectSpaceNormal;
                    description.Tangent = IN.ObjectSpaceTangent;
                    return description;
                }
            
            // Custom interpolators, pre surface
            #ifdef FEATURES_GRAPH_VERTEX
            Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
            {
            return output;
            }
            #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
            #endif
            
            // Graph Pixel
            struct SurfaceDescription
                {
                };
                
                SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
                {
                    SurfaceDescription surface = (SurfaceDescription)0;
                    return surface;
                }
            
            // --------------------------------------------------
            // Build Graph Inputs
            #ifdef HAVE_VFX_MODIFICATION
            #define VFX_SRP_ATTRIBUTES Attributes
            #define VFX_SRP_VARYINGS Varyings
            #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
            #endif
            VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
                {
                    VertexDescriptionInputs output;
                    ZERO_INITIALIZE(VertexDescriptionInputs, output);
                
                    output.ObjectSpaceNormal =                          input.normalOS;
                    output.ObjectSpaceTangent =                         input.tangentOS.xyz;
                    output.ObjectSpacePosition =                        input.positionOS;
                    output.WorldSpacePosition =                         TransformObjectToWorld(input.positionOS);
                    output.uv0 =                                        input.uv0;
                    output.TimeParameters =                             _TimeParameters.xyz;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                
                    return output;
                }
                
            SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
                {
                    SurfaceDescriptionInputs output;
                    ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
                
                #ifdef HAVE_VFX_MODIFICATION
                #if VFX_USE_GRAPH_VALUES
                    uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
                    /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
                #endif
                    /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
                
                #endif
                
                    
                
                
                
                
                
                
                    #if UNITY_UV_STARTS_AT_TOP
                    #else
                    #endif
                
                
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
                #else
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                #endif
                #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                
                        return output;
                }
                
            
            // --------------------------------------------------
            // Main
            
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/DepthOnlyPass.hlsl"
            
            // --------------------------------------------------
            // Visual Effect Vertex Invocations
            #ifdef HAVE_VFX_MODIFICATION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
            #endif
            
            ENDHLSL
            }
            Pass
            {
                Name "MotionVectors"
                Tags
                {
                    "LightMode" = "MotionVectors"
                }
            
            // Render State
            Cull Back
                ZTest LEqual
                ZWrite On
                ColorMask RG
            
            // Debug
            // <None>
            
            // --------------------------------------------------
            // Pass
            
            HLSLPROGRAM
            
            // Pragmas
            #pragma target 3.5
                #pragma multi_compile_instancing
                #pragma vertex vert
                #pragma fragment frag
            
            // Keywords
            // PassKeywords: <None>
            // GraphKeywords: <None>
            
            // Defines
            
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define GRAPH_VERTEX_USES_TIME_PARAMETERS_INPUT
            #define FEATURES_GRAPH_VERTEX
            /* WARNING: $splice Could not find named fragment 'PassInstancing' */
            #define SHADERPASS SHADERPASS_MOTION_VECTORS
            
            
            // custom interpolator pre-include
            /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
            
            // Includes
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
            
            // --------------------------------------------------
            // Structs and Packing
            
            // custom interpolators pre packing
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
            
            struct Attributes
                {
                     float3 positionOS : POSITION;
                     float4 uv0 : TEXCOORD0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(ATTRIBUTES_NEED_INSTANCEID)
                     uint instanceID : INSTANCEID_SEMANTIC;
                    #endif
                };
                struct Varyings
                {
                     float4 positionCS : SV_POSITION;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
                struct SurfaceDescriptionInputs
                {
                };
                struct VertexDescriptionInputs
                {
                     float3 ObjectSpacePosition;
                     float3 WorldSpacePosition;
                     float4 uv0;
                     float3 TimeParameters;
                };
                struct PackedVaryings
                {
                     float4 positionCS : SV_POSITION;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
            
            PackedVaryings PackVaryings (Varyings input)
                {
                    PackedVaryings output;
                    ZERO_INITIALIZE(PackedVaryings, output);
                    output.positionCS = input.positionCS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
                Varyings UnpackVaryings (PackedVaryings input)
                {
                    Varyings output;
                    output.positionCS = input.positionCS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
            
            // --------------------------------------------------
            // Graph
            
            // Graph Properties
            CBUFFER_START(UnityPerMaterial)
                float _WindMovement;
                float4 _Texture2D_TexelSize;
                UNITY_TEXTURE_STREAMING_DEBUG_VARS;
                CBUFFER_END
                
                
                // Object and Global properties
                SAMPLER(SamplerState_Linear_Repeat);
                TEXTURE2D(_Texture2D);
                SAMPLER(sampler_Texture2D);
            
            // Graph Includes
            #include_with_pragmas "Assets/Assets/Shader/CustomGrassInstanced.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
            
            // -- Property used by ScenePickingPass
            #ifdef SCENEPICKINGPASS
            float4 _SelectionID;
            #endif
            
            // -- Properties used by SceneSelectionPass
            #ifdef SCENESELECTIONPASS
            int _ObjectId;
            int _PassValue;
            #endif
            
            // Graph Functions
            
                void Unity_Combine_float(float R, float G, float B, float A, out float4 RGBA, out float3 RGB, out float2 RG)
                {
                    RGBA = float4(R, G, B, A);
                    RGB = float3(R, G, B);
                    RG = float2(R, G);
                }
                
                // unity-custom-func-begin
                void RunProcedural_float(float3 In, out float3 Out){
                    #pragma instancing_options procedural:ConfigureProcedural
                    Out = In;
                }
                // unity-custom-func-end
                
                void Unity_Add_float3(float3 A, float3 B, out float3 Out)
                {
                    Out = A + B;
                }
                
                void Unity_Multiply_float_float(float A, float B, out float Out)
                {
                    Out = A * B;
                }
                
                void Unity_TilingAndOffset_float(float2 UV, float2 Tiling, float2 Offset, out float2 Out)
                {
                    Out = UV * Tiling + Offset;
                }
                
                float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
                {
                    float2 i = floor(uv);
                    float2 f = frac(uv);
                    f = f * f * (3.0 - 2.0 * f);
                    uv = abs(frac(uv) - 0.5);
                    float2 c0 = i + float2(0.0, 0.0);
                    float2 c1 = i + float2(1.0, 0.0);
                    float2 c2 = i + float2(0.0, 1.0);
                    float2 c3 = i + float2(1.0, 1.0);
                    float r0; Hash_Tchou_2_1_float(c0, r0);
                    float r1; Hash_Tchou_2_1_float(c1, r1);
                    float r2; Hash_Tchou_2_1_float(c2, r2);
                    float r3; Hash_Tchou_2_1_float(c3, r3);
                    float bottomOfGrid = lerp(r0, r1, f.x);
                    float topOfGrid = lerp(r2, r3, f.x);
                    float t = lerp(bottomOfGrid, topOfGrid, f.y);
                    return t;
                }
                
                void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
                {
                    float freq, amp;
                    Out = 0.0f;
                    freq = pow(2.0, float(0));
                    amp = pow(0.5, float(3-0));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(1));
                    amp = pow(0.5, float(3-1));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(2));
                    amp = pow(0.5, float(3-2));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                }
                
                void Unity_Subtract_float(float A, float B, out float Out)
                {
                    Out = A - B;
                }
                
                void Unity_Add_float(float A, float B, out float Out)
                {
                    Out = A + B;
                }
                
                void Unity_Lerp_float3(float3 A, float3 B, float3 T, out float3 Out)
                {
                    Out = lerp(A, B, T);
                }
            
            // Custom interpolators pre vertex
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
            
            // Graph Vertex
            struct VertexDescription
                {
                    float3 Position;
                };
                
                VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
                {
                    VertexDescription description = (VertexDescription)0;
                    float2 _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2;
                    ShaderGraphFunction_float(_ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2);
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[0];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[1];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_B_3_Float = 0;
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_A_4_Float = 0;
                    float4 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4;
                    float3 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3;
                    float2 _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2;
                    Unity_Combine_float(_Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float, float(0), _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float, float(0), _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4, _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3, _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2);
                    float3 _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3;
                    RunProcedural_float(IN.WorldSpacePosition, _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3);
                    float3 _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3;
                    Unity_Add_float3((_Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4.xyz), _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3, _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3);
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[0];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[1];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[2];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_A_4_Float = 0;
                    float _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float = _WindMovement;
                    float _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float;
                    Unity_Multiply_float_float(IN.TimeParameters.x, _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float, _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float);
                    float2 _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2;
                    Unity_TilingAndOffset_float((_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3.xy), float2 (1, 1), (_Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float.xx), _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2);
                    float _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float;
                    Unity_SimpleNoise_Deterministic_float(_TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2, float(5), _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float);
                    float _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float;
                    Unity_Subtract_float(_SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float, float(0.3), _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float);
                    float _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float;
                    Unity_Add_float(_Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float, _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float, _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float);
                    float4 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4;
                    float3 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3;
                    float2 _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2;
                    Unity_Combine_float(_Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float, float(0), _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4, _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3, _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2);
                    float4 _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4 = IN.uv0;
                    float _Split_f86eee75c94341269ed686eaa39b96a4_R_1_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[0];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[1];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_B_3_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[2];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_A_4_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[3];
                    float3 _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3;
                    Unity_Lerp_float3(_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3, (_Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4.xyz), (_Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float.xxx), _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3);
                    float3 _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3 = TransformWorldToObject(_Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3.xyz);
                    description.Position = _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    return description;
                }
            
            // Custom interpolators, pre surface
            #ifdef FEATURES_GRAPH_VERTEX
            Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
            {
            return output;
            }
            #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
            #endif
            
            // Graph Pixel
            struct SurfaceDescription
                {
                };
                
                SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
                {
                    SurfaceDescription surface = (SurfaceDescription)0;
                    return surface;
                }
            
            // --------------------------------------------------
            // Build Graph Inputs
            #ifdef HAVE_VFX_MODIFICATION
            #define VFX_SRP_ATTRIBUTES Attributes
            #define VFX_SRP_VARYINGS Varyings
            #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
            #endif
            VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
                {
                    VertexDescriptionInputs output;
                    ZERO_INITIALIZE(VertexDescriptionInputs, output);
                
                    output.ObjectSpacePosition =                        input.positionOS;
                    output.WorldSpacePosition =                         TransformObjectToWorld(input.positionOS);
                    output.uv0 =                                        input.uv0;
                    output.TimeParameters =                             _TimeParameters.xyz;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                
                    return output;
                }
                
            SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
                {
                    SurfaceDescriptionInputs output;
                    ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
                
                #ifdef HAVE_VFX_MODIFICATION
                #if VFX_USE_GRAPH_VALUES
                    uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
                    /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
                #endif
                    /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
                
                #endif
                
                    
                
                
                
                
                
                
                    #if UNITY_UV_STARTS_AT_TOP
                    #else
                    #endif
                
                
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
                #else
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                #endif
                #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                
                        return output;
                }
                
            
            // --------------------------------------------------
            // Main
            
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/MotionVectorPass.hlsl"
            
            // --------------------------------------------------
            // Visual Effect Vertex Invocations
            #ifdef HAVE_VFX_MODIFICATION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
            #endif
            
            ENDHLSL
            }
            Pass
            {
                Name "DepthNormalsOnly"
                Tags
                {
                    "LightMode" = "DepthNormalsOnly"
                }
            
            // Render State
            Cull Back
                ZTest LEqual
                ZWrite On
            
            // Debug
            // <None>
            
            // --------------------------------------------------
            // Pass
            
            HLSLPROGRAM
            
            // Pragmas
            #pragma target 2.0
                #pragma multi_compile_instancing
                #pragma vertex vert
                #pragma fragment frag
            
            // Keywords
            #pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT
            // GraphKeywords: <None>
            
            // Defines
            
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define GRAPH_VERTEX_USES_TIME_PARAMETERS_INPUT
            #define FEATURES_GRAPH_VERTEX_NORMAL_OUTPUT
            #define FEATURES_GRAPH_VERTEX_TANGENT_OUTPUT
            #define VARYINGS_NEED_NORMAL_WS
            #define FEATURES_GRAPH_VERTEX
            /* WARNING: $splice Could not find named fragment 'PassInstancing' */
            #define SHADERPASS SHADERPASS_DEPTHNORMALSONLY
            
            
            // custom interpolator pre-include
            /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
            
            // Includes
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
            
            // --------------------------------------------------
            // Structs and Packing
            
            // custom interpolators pre packing
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
            
            struct Attributes
                {
                     float3 positionOS : POSITION;
                     float3 normalOS : NORMAL;
                     float4 tangentOS : TANGENT;
                     float4 uv0 : TEXCOORD0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(ATTRIBUTES_NEED_INSTANCEID)
                     uint instanceID : INSTANCEID_SEMANTIC;
                    #endif
                };
                struct Varyings
                {
                     float4 positionCS : SV_POSITION;
                     float3 normalWS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
                struct SurfaceDescriptionInputs
                {
                };
                struct VertexDescriptionInputs
                {
                     float3 ObjectSpaceNormal;
                     float3 ObjectSpaceTangent;
                     float3 ObjectSpacePosition;
                     float3 WorldSpacePosition;
                     float4 uv0;
                     float3 TimeParameters;
                };
                struct PackedVaryings
                {
                     float4 positionCS : SV_POSITION;
                     float3 normalWS : INTERP0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
            
            PackedVaryings PackVaryings (Varyings input)
                {
                    PackedVaryings output;
                    ZERO_INITIALIZE(PackedVaryings, output);
                    output.positionCS = input.positionCS;
                    output.normalWS.xyz = input.normalWS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
                Varyings UnpackVaryings (PackedVaryings input)
                {
                    Varyings output;
                    output.positionCS = input.positionCS;
                    output.normalWS = input.normalWS.xyz;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
            
            // --------------------------------------------------
            // Graph
            
            // Graph Properties
            CBUFFER_START(UnityPerMaterial)
                float _WindMovement;
                float4 _Texture2D_TexelSize;
                UNITY_TEXTURE_STREAMING_DEBUG_VARS;
                CBUFFER_END
                
                
                // Object and Global properties
                SAMPLER(SamplerState_Linear_Repeat);
                TEXTURE2D(_Texture2D);
                SAMPLER(sampler_Texture2D);
            
            // Graph Includes
            #include_with_pragmas "Assets/Assets/Shader/CustomGrassInstanced.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
            
            // -- Property used by ScenePickingPass
            #ifdef SCENEPICKINGPASS
            float4 _SelectionID;
            #endif
            
            // -- Properties used by SceneSelectionPass
            #ifdef SCENESELECTIONPASS
            int _ObjectId;
            int _PassValue;
            #endif
            
            // Graph Functions
            
                void Unity_Combine_float(float R, float G, float B, float A, out float4 RGBA, out float3 RGB, out float2 RG)
                {
                    RGBA = float4(R, G, B, A);
                    RGB = float3(R, G, B);
                    RG = float2(R, G);
                }
                
                // unity-custom-func-begin
                void RunProcedural_float(float3 In, out float3 Out){
                    #pragma instancing_options procedural:ConfigureProcedural
                    Out = In;
                }
                // unity-custom-func-end
                
                void Unity_Add_float3(float3 A, float3 B, out float3 Out)
                {
                    Out = A + B;
                }
                
                void Unity_Multiply_float_float(float A, float B, out float Out)
                {
                    Out = A * B;
                }
                
                void Unity_TilingAndOffset_float(float2 UV, float2 Tiling, float2 Offset, out float2 Out)
                {
                    Out = UV * Tiling + Offset;
                }
                
                float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
                {
                    float2 i = floor(uv);
                    float2 f = frac(uv);
                    f = f * f * (3.0 - 2.0 * f);
                    uv = abs(frac(uv) - 0.5);
                    float2 c0 = i + float2(0.0, 0.0);
                    float2 c1 = i + float2(1.0, 0.0);
                    float2 c2 = i + float2(0.0, 1.0);
                    float2 c3 = i + float2(1.0, 1.0);
                    float r0; Hash_Tchou_2_1_float(c0, r0);
                    float r1; Hash_Tchou_2_1_float(c1, r1);
                    float r2; Hash_Tchou_2_1_float(c2, r2);
                    float r3; Hash_Tchou_2_1_float(c3, r3);
                    float bottomOfGrid = lerp(r0, r1, f.x);
                    float topOfGrid = lerp(r2, r3, f.x);
                    float t = lerp(bottomOfGrid, topOfGrid, f.y);
                    return t;
                }
                
                void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
                {
                    float freq, amp;
                    Out = 0.0f;
                    freq = pow(2.0, float(0));
                    amp = pow(0.5, float(3-0));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(1));
                    amp = pow(0.5, float(3-1));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(2));
                    amp = pow(0.5, float(3-2));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                }
                
                void Unity_Subtract_float(float A, float B, out float Out)
                {
                    Out = A - B;
                }
                
                void Unity_Add_float(float A, float B, out float Out)
                {
                    Out = A + B;
                }
                
                void Unity_Lerp_float3(float3 A, float3 B, float3 T, out float3 Out)
                {
                    Out = lerp(A, B, T);
                }
            
            // Custom interpolators pre vertex
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
            
            // Graph Vertex
            struct VertexDescription
                {
                    float3 Position;
                    float3 Normal;
                    float3 Tangent;
                };
                
                VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
                {
                    VertexDescription description = (VertexDescription)0;
                    float2 _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2;
                    ShaderGraphFunction_float(_ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2);
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[0];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[1];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_B_3_Float = 0;
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_A_4_Float = 0;
                    float4 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4;
                    float3 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3;
                    float2 _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2;
                    Unity_Combine_float(_Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float, float(0), _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float, float(0), _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4, _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3, _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2);
                    float3 _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3;
                    RunProcedural_float(IN.WorldSpacePosition, _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3);
                    float3 _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3;
                    Unity_Add_float3((_Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4.xyz), _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3, _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3);
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[0];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[1];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[2];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_A_4_Float = 0;
                    float _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float = _WindMovement;
                    float _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float;
                    Unity_Multiply_float_float(IN.TimeParameters.x, _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float, _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float);
                    float2 _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2;
                    Unity_TilingAndOffset_float((_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3.xy), float2 (1, 1), (_Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float.xx), _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2);
                    float _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float;
                    Unity_SimpleNoise_Deterministic_float(_TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2, float(5), _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float);
                    float _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float;
                    Unity_Subtract_float(_SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float, float(0.3), _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float);
                    float _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float;
                    Unity_Add_float(_Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float, _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float, _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float);
                    float4 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4;
                    float3 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3;
                    float2 _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2;
                    Unity_Combine_float(_Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float, float(0), _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4, _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3, _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2);
                    float4 _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4 = IN.uv0;
                    float _Split_f86eee75c94341269ed686eaa39b96a4_R_1_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[0];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[1];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_B_3_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[2];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_A_4_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[3];
                    float3 _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3;
                    Unity_Lerp_float3(_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3, (_Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4.xyz), (_Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float.xxx), _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3);
                    float3 _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3 = TransformWorldToObject(_Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3.xyz);
                    description.Position = _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    description.Normal = IN.ObjectSpaceNormal;
                    description.Tangent = IN.ObjectSpaceTangent;
                    return description;
                }
            
            // Custom interpolators, pre surface
            #ifdef FEATURES_GRAPH_VERTEX
            Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
            {
            return output;
            }
            #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
            #endif
            
            // Graph Pixel
            struct SurfaceDescription
                {
                };
                
                SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
                {
                    SurfaceDescription surface = (SurfaceDescription)0;
                    return surface;
                }
            
            // --------------------------------------------------
            // Build Graph Inputs
            #ifdef HAVE_VFX_MODIFICATION
            #define VFX_SRP_ATTRIBUTES Attributes
            #define VFX_SRP_VARYINGS Varyings
            #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
            #endif
            VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
                {
                    VertexDescriptionInputs output;
                    ZERO_INITIALIZE(VertexDescriptionInputs, output);
                
                    output.ObjectSpaceNormal =                          input.normalOS;
                    output.ObjectSpaceTangent =                         input.tangentOS.xyz;
                    output.ObjectSpacePosition =                        input.positionOS;
                    output.WorldSpacePosition =                         TransformObjectToWorld(input.positionOS);
                    output.uv0 =                                        input.uv0;
                    output.TimeParameters =                             _TimeParameters.xyz;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                
                    return output;
                }
                
            SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
                {
                    SurfaceDescriptionInputs output;
                    ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
                
                #ifdef HAVE_VFX_MODIFICATION
                #if VFX_USE_GRAPH_VALUES
                    uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
                    /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
                #endif
                    /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
                
                #endif
                
                    
                
                
                
                
                
                
                    #if UNITY_UV_STARTS_AT_TOP
                    #else
                    #endif
                
                
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
                #else
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                #endif
                #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                
                        return output;
                }
                
            
            // --------------------------------------------------
            // Main
            
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/DepthNormalsOnlyPass.hlsl"
            
            // --------------------------------------------------
            // Visual Effect Vertex Invocations
            #ifdef HAVE_VFX_MODIFICATION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
            #endif
            
            ENDHLSL
            }
            Pass
            {
                Name "ShadowCaster"
                Tags
                {
                    "LightMode" = "ShadowCaster"
                }
            
            // Render State
            Cull Back
                ZTest LEqual
                ZWrite On
                ColorMask 0
            
            // Debug
            // <None>
            
            // --------------------------------------------------
            // Pass
            
            HLSLPROGRAM
            
            // Pragmas
            #pragma target 2.0
                #pragma multi_compile_instancing
                #pragma vertex vert
                #pragma fragment frag
            
            // Keywords
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            // GraphKeywords: <None>
            
            // Defines
            
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define GRAPH_VERTEX_USES_TIME_PARAMETERS_INPUT
            #define FEATURES_GRAPH_VERTEX_NORMAL_OUTPUT
            #define FEATURES_GRAPH_VERTEX_TANGENT_OUTPUT
            #define VARYINGS_NEED_NORMAL_WS
            #define FEATURES_GRAPH_VERTEX
            /* WARNING: $splice Could not find named fragment 'PassInstancing' */
            #define SHADERPASS SHADERPASS_SHADOWCASTER
            
            
            // custom interpolator pre-include
            /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
            
            // Includes
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
            
            // --------------------------------------------------
            // Structs and Packing
            
            // custom interpolators pre packing
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
            
            struct Attributes
                {
                     float3 positionOS : POSITION;
                     float3 normalOS : NORMAL;
                     float4 tangentOS : TANGENT;
                     float4 uv0 : TEXCOORD0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(ATTRIBUTES_NEED_INSTANCEID)
                     uint instanceID : INSTANCEID_SEMANTIC;
                    #endif
                };
                struct Varyings
                {
                     float4 positionCS : SV_POSITION;
                     float3 normalWS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
                struct SurfaceDescriptionInputs
                {
                };
                struct VertexDescriptionInputs
                {
                     float3 ObjectSpaceNormal;
                     float3 ObjectSpaceTangent;
                     float3 ObjectSpacePosition;
                     float3 WorldSpacePosition;
                     float4 uv0;
                     float3 TimeParameters;
                };
                struct PackedVaryings
                {
                     float4 positionCS : SV_POSITION;
                     float3 normalWS : INTERP0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
            
            PackedVaryings PackVaryings (Varyings input)
                {
                    PackedVaryings output;
                    ZERO_INITIALIZE(PackedVaryings, output);
                    output.positionCS = input.positionCS;
                    output.normalWS.xyz = input.normalWS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
                Varyings UnpackVaryings (PackedVaryings input)
                {
                    Varyings output;
                    output.positionCS = input.positionCS;
                    output.normalWS = input.normalWS.xyz;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
            
            // --------------------------------------------------
            // Graph
            
            // Graph Properties
            CBUFFER_START(UnityPerMaterial)
                float _WindMovement;
                float4 _Texture2D_TexelSize;
                UNITY_TEXTURE_STREAMING_DEBUG_VARS;
                CBUFFER_END
                
                
                // Object and Global properties
                SAMPLER(SamplerState_Linear_Repeat);
                TEXTURE2D(_Texture2D);
                SAMPLER(sampler_Texture2D);
            
            // Graph Includes
            #include_with_pragmas "Assets/Assets/Shader/CustomGrassInstanced.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
            
            // -- Property used by ScenePickingPass
            #ifdef SCENEPICKINGPASS
            float4 _SelectionID;
            #endif
            
            // -- Properties used by SceneSelectionPass
            #ifdef SCENESELECTIONPASS
            int _ObjectId;
            int _PassValue;
            #endif
            
            // Graph Functions
            
                void Unity_Combine_float(float R, float G, float B, float A, out float4 RGBA, out float3 RGB, out float2 RG)
                {
                    RGBA = float4(R, G, B, A);
                    RGB = float3(R, G, B);
                    RG = float2(R, G);
                }
                
                // unity-custom-func-begin
                void RunProcedural_float(float3 In, out float3 Out){
                    #pragma instancing_options procedural:ConfigureProcedural
                    Out = In;
                }
                // unity-custom-func-end
                
                void Unity_Add_float3(float3 A, float3 B, out float3 Out)
                {
                    Out = A + B;
                }
                
                void Unity_Multiply_float_float(float A, float B, out float Out)
                {
                    Out = A * B;
                }
                
                void Unity_TilingAndOffset_float(float2 UV, float2 Tiling, float2 Offset, out float2 Out)
                {
                    Out = UV * Tiling + Offset;
                }
                
                float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
                {
                    float2 i = floor(uv);
                    float2 f = frac(uv);
                    f = f * f * (3.0 - 2.0 * f);
                    uv = abs(frac(uv) - 0.5);
                    float2 c0 = i + float2(0.0, 0.0);
                    float2 c1 = i + float2(1.0, 0.0);
                    float2 c2 = i + float2(0.0, 1.0);
                    float2 c3 = i + float2(1.0, 1.0);
                    float r0; Hash_Tchou_2_1_float(c0, r0);
                    float r1; Hash_Tchou_2_1_float(c1, r1);
                    float r2; Hash_Tchou_2_1_float(c2, r2);
                    float r3; Hash_Tchou_2_1_float(c3, r3);
                    float bottomOfGrid = lerp(r0, r1, f.x);
                    float topOfGrid = lerp(r2, r3, f.x);
                    float t = lerp(bottomOfGrid, topOfGrid, f.y);
                    return t;
                }
                
                void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
                {
                    float freq, amp;
                    Out = 0.0f;
                    freq = pow(2.0, float(0));
                    amp = pow(0.5, float(3-0));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(1));
                    amp = pow(0.5, float(3-1));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(2));
                    amp = pow(0.5, float(3-2));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                }
                
                void Unity_Subtract_float(float A, float B, out float Out)
                {
                    Out = A - B;
                }
                
                void Unity_Add_float(float A, float B, out float Out)
                {
                    Out = A + B;
                }
                
                void Unity_Lerp_float3(float3 A, float3 B, float3 T, out float3 Out)
                {
                    Out = lerp(A, B, T);
                }
            
            // Custom interpolators pre vertex
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
            
            // Graph Vertex
            struct VertexDescription
                {
                    float3 Position;
                    float3 Normal;
                    float3 Tangent;
                };
                
                VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
                {
                    VertexDescription description = (VertexDescription)0;
                    float2 _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2;
                    ShaderGraphFunction_float(_ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2);
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[0];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[1];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_B_3_Float = 0;
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_A_4_Float = 0;
                    float4 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4;
                    float3 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3;
                    float2 _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2;
                    Unity_Combine_float(_Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float, float(0), _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float, float(0), _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4, _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3, _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2);
                    float3 _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3;
                    RunProcedural_float(IN.WorldSpacePosition, _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3);
                    float3 _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3;
                    Unity_Add_float3((_Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4.xyz), _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3, _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3);
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[0];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[1];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[2];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_A_4_Float = 0;
                    float _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float = _WindMovement;
                    float _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float;
                    Unity_Multiply_float_float(IN.TimeParameters.x, _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float, _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float);
                    float2 _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2;
                    Unity_TilingAndOffset_float((_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3.xy), float2 (1, 1), (_Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float.xx), _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2);
                    float _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float;
                    Unity_SimpleNoise_Deterministic_float(_TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2, float(5), _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float);
                    float _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float;
                    Unity_Subtract_float(_SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float, float(0.3), _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float);
                    float _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float;
                    Unity_Add_float(_Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float, _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float, _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float);
                    float4 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4;
                    float3 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3;
                    float2 _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2;
                    Unity_Combine_float(_Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float, float(0), _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4, _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3, _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2);
                    float4 _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4 = IN.uv0;
                    float _Split_f86eee75c94341269ed686eaa39b96a4_R_1_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[0];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[1];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_B_3_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[2];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_A_4_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[3];
                    float3 _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3;
                    Unity_Lerp_float3(_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3, (_Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4.xyz), (_Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float.xxx), _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3);
                    float3 _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3 = TransformWorldToObject(_Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3.xyz);
                    description.Position = _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    description.Normal = IN.ObjectSpaceNormal;
                    description.Tangent = IN.ObjectSpaceTangent;
                    return description;
                }
            
            // Custom interpolators, pre surface
            #ifdef FEATURES_GRAPH_VERTEX
            Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
            {
            return output;
            }
            #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
            #endif
            
            // Graph Pixel
            struct SurfaceDescription
                {
                };
                
                SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
                {
                    SurfaceDescription surface = (SurfaceDescription)0;
                    return surface;
                }
            
            // --------------------------------------------------
            // Build Graph Inputs
            #ifdef HAVE_VFX_MODIFICATION
            #define VFX_SRP_ATTRIBUTES Attributes
            #define VFX_SRP_VARYINGS Varyings
            #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
            #endif
            VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
                {
                    VertexDescriptionInputs output;
                    ZERO_INITIALIZE(VertexDescriptionInputs, output);
                
                    output.ObjectSpaceNormal =                          input.normalOS;
                    output.ObjectSpaceTangent =                         input.tangentOS.xyz;
                    output.ObjectSpacePosition =                        input.positionOS;
                    output.WorldSpacePosition =                         TransformObjectToWorld(input.positionOS);
                    output.uv0 =                                        input.uv0;
                    output.TimeParameters =                             _TimeParameters.xyz;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                
                    return output;
                }
                
            SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
                {
                    SurfaceDescriptionInputs output;
                    ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
                
                #ifdef HAVE_VFX_MODIFICATION
                #if VFX_USE_GRAPH_VALUES
                    uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
                    /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
                #endif
                    /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
                
                #endif
                
                    
                
                
                
                
                
                
                    #if UNITY_UV_STARTS_AT_TOP
                    #else
                    #endif
                
                
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
                #else
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                #endif
                #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                
                        return output;
                }
                
            
            // --------------------------------------------------
            // Main
            
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShadowCasterPass.hlsl"
            
            // --------------------------------------------------
            // Visual Effect Vertex Invocations
            #ifdef HAVE_VFX_MODIFICATION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
            #endif
            
            ENDHLSL
            }
            Pass
            {
                Name "GBuffer"
                Tags
                {
                    "LightMode" = "UniversalGBuffer"
                }
            
            // Render State
            Cull Back
                Blend One Zero
                ZTest LEqual
                ZWrite On
            
            // Debug
            // <None>
            
            // --------------------------------------------------
            // Pass
            
            HLSLPROGRAM
            
            // Pragmas
            #pragma target 4.5
                #pragma exclude_renderers gles3 glcore
                #pragma multi_compile_instancing
                #pragma multi_compile_fog
                #pragma instancing_options renderinglayer
                #pragma vertex vert
                #pragma fragment frag
            
            // Keywords
            #pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
                #pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
            // GraphKeywords: <None>
            
            // Defines
            
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define GRAPH_VERTEX_USES_TIME_PARAMETERS_INPUT
            #define FEATURES_GRAPH_VERTEX_NORMAL_OUTPUT
            #define FEATURES_GRAPH_VERTEX_TANGENT_OUTPUT
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define FEATURES_GRAPH_VERTEX
            /* WARNING: $splice Could not find named fragment 'PassInstancing' */
            #define SHADERPASS SHADERPASS_GBUFFER
            
            
            // custom interpolator pre-include
            /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
            
            // Includes
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
            
            // --------------------------------------------------
            // Structs and Packing
            
            // custom interpolators pre packing
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
            
            struct Attributes
                {
                     float3 positionOS : POSITION;
                     float3 normalOS : NORMAL;
                     float4 tangentOS : TANGENT;
                     float4 uv0 : TEXCOORD0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(ATTRIBUTES_NEED_INSTANCEID)
                     uint instanceID : INSTANCEID_SEMANTIC;
                    #endif
                };
                struct Varyings
                {
                     float4 positionCS : SV_POSITION;
                     float3 positionWS;
                     float3 normalWS;
                     float4 texCoord0;
                    #if !defined(LIGHTMAP_ON)
                     float3 sh;
                    #endif
                    #if defined(USE_APV_PROBE_OCCLUSION)
                     float4 probeOcclusion;
                    #endif
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
                struct SurfaceDescriptionInputs
                {
                     float4 uv0;
                };
                struct VertexDescriptionInputs
                {
                     float3 ObjectSpaceNormal;
                     float3 ObjectSpaceTangent;
                     float3 ObjectSpacePosition;
                     float3 WorldSpacePosition;
                     float4 uv0;
                     float3 TimeParameters;
                };
                struct PackedVaryings
                {
                     float4 positionCS : SV_POSITION;
                    #if !defined(LIGHTMAP_ON)
                     float3 sh : INTERP0;
                    #endif
                    #if defined(USE_APV_PROBE_OCCLUSION)
                     float4 probeOcclusion : INTERP1;
                    #endif
                     float4 texCoord0 : INTERP2;
                     float3 positionWS : INTERP3;
                     float3 normalWS : INTERP4;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
            
            PackedVaryings PackVaryings (Varyings input)
                {
                    PackedVaryings output;
                    ZERO_INITIALIZE(PackedVaryings, output);
                    output.positionCS = input.positionCS;
                    #if !defined(LIGHTMAP_ON)
                    output.sh = input.sh;
                    #endif
                    #if defined(USE_APV_PROBE_OCCLUSION)
                    output.probeOcclusion = input.probeOcclusion;
                    #endif
                    output.texCoord0.xyzw = input.texCoord0;
                    output.positionWS.xyz = input.positionWS;
                    output.normalWS.xyz = input.normalWS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
                Varyings UnpackVaryings (PackedVaryings input)
                {
                    Varyings output;
                    output.positionCS = input.positionCS;
                    #if !defined(LIGHTMAP_ON)
                    output.sh = input.sh;
                    #endif
                    #if defined(USE_APV_PROBE_OCCLUSION)
                    output.probeOcclusion = input.probeOcclusion;
                    #endif
                    output.texCoord0 = input.texCoord0.xyzw;
                    output.positionWS = input.positionWS.xyz;
                    output.normalWS = input.normalWS.xyz;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
            
            // --------------------------------------------------
            // Graph
            
            // Graph Properties
            CBUFFER_START(UnityPerMaterial)
                float _WindMovement;
                float4 _Texture2D_TexelSize;
                UNITY_TEXTURE_STREAMING_DEBUG_VARS;
                CBUFFER_END
                
                
                // Object and Global properties
                SAMPLER(SamplerState_Linear_Repeat);
                TEXTURE2D(_Texture2D);
                SAMPLER(sampler_Texture2D);
            
            // Graph Includes
            #include_with_pragmas "Assets/Assets/Shader/CustomGrassInstanced.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
            
            // -- Property used by ScenePickingPass
            #ifdef SCENEPICKINGPASS
            float4 _SelectionID;
            #endif
            
            // -- Properties used by SceneSelectionPass
            #ifdef SCENESELECTIONPASS
            int _ObjectId;
            int _PassValue;
            #endif
            
            // Graph Functions
            
                void Unity_Combine_float(float R, float G, float B, float A, out float4 RGBA, out float3 RGB, out float2 RG)
                {
                    RGBA = float4(R, G, B, A);
                    RGB = float3(R, G, B);
                    RG = float2(R, G);
                }
                
                // unity-custom-func-begin
                void RunProcedural_float(float3 In, out float3 Out){
                    #pragma instancing_options procedural:ConfigureProcedural
                    Out = In;
                }
                // unity-custom-func-end
                
                void Unity_Add_float3(float3 A, float3 B, out float3 Out)
                {
                    Out = A + B;
                }
                
                void Unity_Multiply_float_float(float A, float B, out float Out)
                {
                    Out = A * B;
                }
                
                void Unity_TilingAndOffset_float(float2 UV, float2 Tiling, float2 Offset, out float2 Out)
                {
                    Out = UV * Tiling + Offset;
                }
                
                float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
                {
                    float2 i = floor(uv);
                    float2 f = frac(uv);
                    f = f * f * (3.0 - 2.0 * f);
                    uv = abs(frac(uv) - 0.5);
                    float2 c0 = i + float2(0.0, 0.0);
                    float2 c1 = i + float2(1.0, 0.0);
                    float2 c2 = i + float2(0.0, 1.0);
                    float2 c3 = i + float2(1.0, 1.0);
                    float r0; Hash_Tchou_2_1_float(c0, r0);
                    float r1; Hash_Tchou_2_1_float(c1, r1);
                    float r2; Hash_Tchou_2_1_float(c2, r2);
                    float r3; Hash_Tchou_2_1_float(c3, r3);
                    float bottomOfGrid = lerp(r0, r1, f.x);
                    float topOfGrid = lerp(r2, r3, f.x);
                    float t = lerp(bottomOfGrid, topOfGrid, f.y);
                    return t;
                }
                
                void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
                {
                    float freq, amp;
                    Out = 0.0f;
                    freq = pow(2.0, float(0));
                    amp = pow(0.5, float(3-0));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(1));
                    amp = pow(0.5, float(3-1));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(2));
                    amp = pow(0.5, float(3-2));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                }
                
                void Unity_Subtract_float(float A, float B, out float Out)
                {
                    Out = A - B;
                }
                
                void Unity_Add_float(float A, float B, out float Out)
                {
                    Out = A + B;
                }
                
                void Unity_Lerp_float3(float3 A, float3 B, float3 T, out float3 Out)
                {
                    Out = lerp(A, B, T);
                }
            
            // Custom interpolators pre vertex
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
            
            // Graph Vertex
            struct VertexDescription
                {
                    float3 Position;
                    float3 Normal;
                    float3 Tangent;
                };
                
                VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
                {
                    VertexDescription description = (VertexDescription)0;
                    float2 _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2;
                    ShaderGraphFunction_float(_ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2);
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[0];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[1];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_B_3_Float = 0;
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_A_4_Float = 0;
                    float4 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4;
                    float3 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3;
                    float2 _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2;
                    Unity_Combine_float(_Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float, float(0), _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float, float(0), _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4, _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3, _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2);
                    float3 _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3;
                    RunProcedural_float(IN.WorldSpacePosition, _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3);
                    float3 _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3;
                    Unity_Add_float3((_Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4.xyz), _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3, _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3);
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[0];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[1];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[2];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_A_4_Float = 0;
                    float _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float = _WindMovement;
                    float _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float;
                    Unity_Multiply_float_float(IN.TimeParameters.x, _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float, _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float);
                    float2 _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2;
                    Unity_TilingAndOffset_float((_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3.xy), float2 (1, 1), (_Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float.xx), _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2);
                    float _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float;
                    Unity_SimpleNoise_Deterministic_float(_TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2, float(5), _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float);
                    float _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float;
                    Unity_Subtract_float(_SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float, float(0.3), _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float);
                    float _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float;
                    Unity_Add_float(_Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float, _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float, _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float);
                    float4 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4;
                    float3 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3;
                    float2 _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2;
                    Unity_Combine_float(_Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float, float(0), _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4, _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3, _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2);
                    float4 _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4 = IN.uv0;
                    float _Split_f86eee75c94341269ed686eaa39b96a4_R_1_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[0];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[1];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_B_3_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[2];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_A_4_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[3];
                    float3 _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3;
                    Unity_Lerp_float3(_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3, (_Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4.xyz), (_Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float.xxx), _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3);
                    float3 _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3 = TransformWorldToObject(_Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3.xyz);
                    description.Position = _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    description.Normal = IN.ObjectSpaceNormal;
                    description.Tangent = IN.ObjectSpaceTangent;
                    return description;
                }
            
            // Custom interpolators, pre surface
            #ifdef FEATURES_GRAPH_VERTEX
            Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
            {
            return output;
            }
            #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
            #endif
            
            // Graph Pixel
            struct SurfaceDescription
                {
                    float3 BaseColor;
                };
                
                SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
                {
                    SurfaceDescription surface = (SurfaceDescription)0;
                    UnityTexture2D _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D = UnityBuildTexture2DStructNoScale(_Texture2D);
                    float4 _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4 = SAMPLE_TEXTURE2D(_Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.tex, _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.samplerstate, _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.GetTransformedUV(IN.uv0.xy) );
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_R_4_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.r;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_G_5_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.g;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_B_6_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.b;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_A_7_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.a;
                    surface.BaseColor = (_SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.xyz);
                    return surface;
                }
            
            // --------------------------------------------------
            // Build Graph Inputs
            #ifdef HAVE_VFX_MODIFICATION
            #define VFX_SRP_ATTRIBUTES Attributes
            #define VFX_SRP_VARYINGS Varyings
            #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
            #endif
            VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
                {
                    VertexDescriptionInputs output;
                    ZERO_INITIALIZE(VertexDescriptionInputs, output);
                
                    output.ObjectSpaceNormal =                          input.normalOS;
                    output.ObjectSpaceTangent =                         input.tangentOS.xyz;
                    output.ObjectSpacePosition =                        input.positionOS;
                    output.WorldSpacePosition =                         TransformObjectToWorld(input.positionOS);
                    output.uv0 =                                        input.uv0;
                    output.TimeParameters =                             _TimeParameters.xyz;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                
                    return output;
                }
                
            SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
                {
                    SurfaceDescriptionInputs output;
                    ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
                
                #ifdef HAVE_VFX_MODIFICATION
                #if VFX_USE_GRAPH_VALUES
                    uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
                    /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
                #endif
                    /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
                
                #endif
                
                    
                
                
                
                
                
                
                    #if UNITY_UV_STARTS_AT_TOP
                    #else
                    #endif
                
                
                    output.uv0 = input.texCoord0;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
                #else
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                #endif
                #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                
                        return output;
                }
                
            
            // --------------------------------------------------
            // Main
            
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/UnlitGBufferPass.hlsl"
            
            // --------------------------------------------------
            // Visual Effect Vertex Invocations
            #ifdef HAVE_VFX_MODIFICATION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
            #endif
            
            ENDHLSL
            }
            Pass
            {
                Name "SceneSelectionPass"
                Tags
                {
                    "LightMode" = "SceneSelectionPass"
                }
            
            // Render State
            Cull Off
            
            // Debug
            // <None>
            
            // --------------------------------------------------
            // Pass
            
            HLSLPROGRAM
            
            // Pragmas
            #pragma target 2.0
                #pragma vertex vert
                #pragma fragment frag
            
            // Keywords
            // PassKeywords: <None>
            // GraphKeywords: <None>
            
            // Defines
            
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define GRAPH_VERTEX_USES_TIME_PARAMETERS_INPUT
            #define FEATURES_GRAPH_VERTEX_NORMAL_OUTPUT
            #define FEATURES_GRAPH_VERTEX_TANGENT_OUTPUT
            #define FEATURES_GRAPH_VERTEX
            /* WARNING: $splice Could not find named fragment 'PassInstancing' */
            #define SHADERPASS SHADERPASS_DEPTHONLY
                #define SCENESELECTIONPASS 1
                #define ALPHA_CLIP_THRESHOLD 1
            
            
            // custom interpolator pre-include
            /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
            
            // Includes
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
            
            // --------------------------------------------------
            // Structs and Packing
            
            // custom interpolators pre packing
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
            
            struct Attributes
                {
                     float3 positionOS : POSITION;
                     float3 normalOS : NORMAL;
                     float4 tangentOS : TANGENT;
                     float4 uv0 : TEXCOORD0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(ATTRIBUTES_NEED_INSTANCEID)
                     uint instanceID : INSTANCEID_SEMANTIC;
                    #endif
                };
                struct Varyings
                {
                     float4 positionCS : SV_POSITION;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
                struct SurfaceDescriptionInputs
                {
                };
                struct VertexDescriptionInputs
                {
                     float3 ObjectSpaceNormal;
                     float3 ObjectSpaceTangent;
                     float3 ObjectSpacePosition;
                     float3 WorldSpacePosition;
                     float4 uv0;
                     float3 TimeParameters;
                };
                struct PackedVaryings
                {
                     float4 positionCS : SV_POSITION;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
            
            PackedVaryings PackVaryings (Varyings input)
                {
                    PackedVaryings output;
                    ZERO_INITIALIZE(PackedVaryings, output);
                    output.positionCS = input.positionCS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
                Varyings UnpackVaryings (PackedVaryings input)
                {
                    Varyings output;
                    output.positionCS = input.positionCS;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
            
            // --------------------------------------------------
            // Graph
            
            // Graph Properties
            CBUFFER_START(UnityPerMaterial)
                float _WindMovement;
                float4 _Texture2D_TexelSize;
                UNITY_TEXTURE_STREAMING_DEBUG_VARS;
                CBUFFER_END
                
                
                // Object and Global properties
                SAMPLER(SamplerState_Linear_Repeat);
                TEXTURE2D(_Texture2D);
                SAMPLER(sampler_Texture2D);
            
            // Graph Includes
            #include_with_pragmas "Assets/Assets/Shader/CustomGrassInstanced.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
            
            // -- Property used by ScenePickingPass
            #ifdef SCENEPICKINGPASS
            float4 _SelectionID;
            #endif
            
            // -- Properties used by SceneSelectionPass
            #ifdef SCENESELECTIONPASS
            int _ObjectId;
            int _PassValue;
            #endif
            
            // Graph Functions
            
                void Unity_Combine_float(float R, float G, float B, float A, out float4 RGBA, out float3 RGB, out float2 RG)
                {
                    RGBA = float4(R, G, B, A);
                    RGB = float3(R, G, B);
                    RG = float2(R, G);
                }
                
                // unity-custom-func-begin
                void RunProcedural_float(float3 In, out float3 Out){
                    #pragma instancing_options procedural:ConfigureProcedural
                    Out = In;
                }
                // unity-custom-func-end
                
                void Unity_Add_float3(float3 A, float3 B, out float3 Out)
                {
                    Out = A + B;
                }
                
                void Unity_Multiply_float_float(float A, float B, out float Out)
                {
                    Out = A * B;
                }
                
                void Unity_TilingAndOffset_float(float2 UV, float2 Tiling, float2 Offset, out float2 Out)
                {
                    Out = UV * Tiling + Offset;
                }
                
                float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
                {
                    float2 i = floor(uv);
                    float2 f = frac(uv);
                    f = f * f * (3.0 - 2.0 * f);
                    uv = abs(frac(uv) - 0.5);
                    float2 c0 = i + float2(0.0, 0.0);
                    float2 c1 = i + float2(1.0, 0.0);
                    float2 c2 = i + float2(0.0, 1.0);
                    float2 c3 = i + float2(1.0, 1.0);
                    float r0; Hash_Tchou_2_1_float(c0, r0);
                    float r1; Hash_Tchou_2_1_float(c1, r1);
                    float r2; Hash_Tchou_2_1_float(c2, r2);
                    float r3; Hash_Tchou_2_1_float(c3, r3);
                    float bottomOfGrid = lerp(r0, r1, f.x);
                    float topOfGrid = lerp(r2, r3, f.x);
                    float t = lerp(bottomOfGrid, topOfGrid, f.y);
                    return t;
                }
                
                void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
                {
                    float freq, amp;
                    Out = 0.0f;
                    freq = pow(2.0, float(0));
                    amp = pow(0.5, float(3-0));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(1));
                    amp = pow(0.5, float(3-1));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(2));
                    amp = pow(0.5, float(3-2));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                }
                
                void Unity_Subtract_float(float A, float B, out float Out)
                {
                    Out = A - B;
                }
                
                void Unity_Add_float(float A, float B, out float Out)
                {
                    Out = A + B;
                }
                
                void Unity_Lerp_float3(float3 A, float3 B, float3 T, out float3 Out)
                {
                    Out = lerp(A, B, T);
                }
            
            // Custom interpolators pre vertex
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
            
            // Graph Vertex
            struct VertexDescription
                {
                    float3 Position;
                    float3 Normal;
                    float3 Tangent;
                };
                
                VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
                {
                    VertexDescription description = (VertexDescription)0;
                    float2 _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2;
                    ShaderGraphFunction_float(_ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2);
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[0];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[1];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_B_3_Float = 0;
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_A_4_Float = 0;
                    float4 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4;
                    float3 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3;
                    float2 _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2;
                    Unity_Combine_float(_Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float, float(0), _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float, float(0), _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4, _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3, _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2);
                    float3 _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3;
                    RunProcedural_float(IN.WorldSpacePosition, _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3);
                    float3 _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3;
                    Unity_Add_float3((_Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4.xyz), _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3, _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3);
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[0];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[1];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[2];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_A_4_Float = 0;
                    float _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float = _WindMovement;
                    float _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float;
                    Unity_Multiply_float_float(IN.TimeParameters.x, _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float, _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float);
                    float2 _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2;
                    Unity_TilingAndOffset_float((_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3.xy), float2 (1, 1), (_Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float.xx), _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2);
                    float _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float;
                    Unity_SimpleNoise_Deterministic_float(_TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2, float(5), _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float);
                    float _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float;
                    Unity_Subtract_float(_SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float, float(0.3), _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float);
                    float _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float;
                    Unity_Add_float(_Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float, _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float, _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float);
                    float4 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4;
                    float3 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3;
                    float2 _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2;
                    Unity_Combine_float(_Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float, float(0), _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4, _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3, _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2);
                    float4 _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4 = IN.uv0;
                    float _Split_f86eee75c94341269ed686eaa39b96a4_R_1_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[0];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[1];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_B_3_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[2];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_A_4_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[3];
                    float3 _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3;
                    Unity_Lerp_float3(_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3, (_Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4.xyz), (_Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float.xxx), _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3);
                    float3 _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3 = TransformWorldToObject(_Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3.xyz);
                    description.Position = _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    description.Normal = IN.ObjectSpaceNormal;
                    description.Tangent = IN.ObjectSpaceTangent;
                    return description;
                }
            
            // Custom interpolators, pre surface
            #ifdef FEATURES_GRAPH_VERTEX
            Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
            {
            return output;
            }
            #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
            #endif
            
            // Graph Pixel
            struct SurfaceDescription
                {
                };
                
                SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
                {
                    SurfaceDescription surface = (SurfaceDescription)0;
                    return surface;
                }
            
            // --------------------------------------------------
            // Build Graph Inputs
            #ifdef HAVE_VFX_MODIFICATION
            #define VFX_SRP_ATTRIBUTES Attributes
            #define VFX_SRP_VARYINGS Varyings
            #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
            #endif
            VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
                {
                    VertexDescriptionInputs output;
                    ZERO_INITIALIZE(VertexDescriptionInputs, output);
                
                    output.ObjectSpaceNormal =                          input.normalOS;
                    output.ObjectSpaceTangent =                         input.tangentOS.xyz;
                    output.ObjectSpacePosition =                        input.positionOS;
                    output.WorldSpacePosition =                         TransformObjectToWorld(input.positionOS);
                    output.uv0 =                                        input.uv0;
                    output.TimeParameters =                             _TimeParameters.xyz;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                
                    return output;
                }
                
            SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
                {
                    SurfaceDescriptionInputs output;
                    ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
                
                #ifdef HAVE_VFX_MODIFICATION
                #if VFX_USE_GRAPH_VALUES
                    uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
                    /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
                #endif
                    /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
                
                #endif
                
                    
                
                
                
                
                
                
                    #if UNITY_UV_STARTS_AT_TOP
                    #else
                    #endif
                
                
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
                #else
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                #endif
                #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                
                        return output;
                }
                
            
            // --------------------------------------------------
            // Main
            
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/SelectionPickingPass.hlsl"
            
            // --------------------------------------------------
            // Visual Effect Vertex Invocations
            #ifdef HAVE_VFX_MODIFICATION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
            #endif
            
            ENDHLSL
            }
            Pass
            {
                Name "ScenePickingPass"
                Tags
                {
                    "LightMode" = "Picking"
                }
            
            // Render State
            Cull Back
            
            // Debug
            // <None>
            
            // --------------------------------------------------
            // Pass
            
            HLSLPROGRAM
            
            // Pragmas
            #pragma target 2.0
                #pragma vertex vert
                #pragma fragment frag
            
            // Keywords
            // PassKeywords: <None>
            // GraphKeywords: <None>
            
            // Defines
            
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define GRAPH_VERTEX_USES_TIME_PARAMETERS_INPUT
            #define FEATURES_GRAPH_VERTEX_NORMAL_OUTPUT
            #define FEATURES_GRAPH_VERTEX_TANGENT_OUTPUT
            #define VARYINGS_NEED_TEXCOORD0
            #define FEATURES_GRAPH_VERTEX
            /* WARNING: $splice Could not find named fragment 'PassInstancing' */
            #define SHADERPASS SHADERPASS_DEPTHONLY
                #define SCENEPICKINGPASS 1
                #define ALPHA_CLIP_THRESHOLD 1
            
            
            // custom interpolator pre-include
            /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
            
            // Includes
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
            
            // --------------------------------------------------
            // Structs and Packing
            
            // custom interpolators pre packing
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
            
            struct Attributes
                {
                     float3 positionOS : POSITION;
                     float3 normalOS : NORMAL;
                     float4 tangentOS : TANGENT;
                     float4 uv0 : TEXCOORD0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(ATTRIBUTES_NEED_INSTANCEID)
                     uint instanceID : INSTANCEID_SEMANTIC;
                    #endif
                };
                struct Varyings
                {
                     float4 positionCS : SV_POSITION;
                     float4 texCoord0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
                struct SurfaceDescriptionInputs
                {
                     float4 uv0;
                };
                struct VertexDescriptionInputs
                {
                     float3 ObjectSpaceNormal;
                     float3 ObjectSpaceTangent;
                     float3 ObjectSpacePosition;
                     float3 WorldSpacePosition;
                     float4 uv0;
                     float3 TimeParameters;
                };
                struct PackedVaryings
                {
                     float4 positionCS : SV_POSITION;
                     float4 texCoord0 : INTERP0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                     uint instanceID : CUSTOM_INSTANCE_ID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                     uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                     uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                     FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
                    #endif
                };
            
            PackedVaryings PackVaryings (Varyings input)
                {
                    PackedVaryings output;
                    ZERO_INITIALIZE(PackedVaryings, output);
                    output.positionCS = input.positionCS;
                    output.texCoord0.xyzw = input.texCoord0;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
                Varyings UnpackVaryings (PackedVaryings input)
                {
                    Varyings output;
                    output.positionCS = input.positionCS;
                    output.texCoord0 = input.texCoord0.xyzw;
                    #if UNITY_ANY_INSTANCING_ENABLED || defined(VARYINGS_NEED_INSTANCEID)
                    output.instanceID = input.instanceID;
                    #endif
                    #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
                    output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
                    #endif
                    #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
                    output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
                    #endif
                    #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                    output.cullFace = input.cullFace;
                    #endif
                    return output;
                }
                
            
            // --------------------------------------------------
            // Graph
            
            // Graph Properties
            CBUFFER_START(UnityPerMaterial)
                float _WindMovement;
                float4 _Texture2D_TexelSize;
                UNITY_TEXTURE_STREAMING_DEBUG_VARS;
                CBUFFER_END
                
                
                // Object and Global properties
                SAMPLER(SamplerState_Linear_Repeat);
                TEXTURE2D(_Texture2D);
                SAMPLER(sampler_Texture2D);
            
            // Graph Includes
            #include_with_pragmas "Assets/Assets/Shader/CustomGrassInstanced.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
            
            // -- Property used by ScenePickingPass
            #ifdef SCENEPICKINGPASS
            float4 _SelectionID;
            #endif
            
            // -- Properties used by SceneSelectionPass
            #ifdef SCENESELECTIONPASS
            int _ObjectId;
            int _PassValue;
            #endif
            
            // Graph Functions
            
                void Unity_Combine_float(float R, float G, float B, float A, out float4 RGBA, out float3 RGB, out float2 RG)
                {
                    RGBA = float4(R, G, B, A);
                    RGB = float3(R, G, B);
                    RG = float2(R, G);
                }
                
                // unity-custom-func-begin
                void RunProcedural_float(float3 In, out float3 Out){
                    #pragma instancing_options procedural:ConfigureProcedural
                    Out = In;
                }
                // unity-custom-func-end
                
                void Unity_Add_float3(float3 A, float3 B, out float3 Out)
                {
                    Out = A + B;
                }
                
                void Unity_Multiply_float_float(float A, float B, out float Out)
                {
                    Out = A * B;
                }
                
                void Unity_TilingAndOffset_float(float2 UV, float2 Tiling, float2 Offset, out float2 Out)
                {
                    Out = UV * Tiling + Offset;
                }
                
                float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
                {
                    float2 i = floor(uv);
                    float2 f = frac(uv);
                    f = f * f * (3.0 - 2.0 * f);
                    uv = abs(frac(uv) - 0.5);
                    float2 c0 = i + float2(0.0, 0.0);
                    float2 c1 = i + float2(1.0, 0.0);
                    float2 c2 = i + float2(0.0, 1.0);
                    float2 c3 = i + float2(1.0, 1.0);
                    float r0; Hash_Tchou_2_1_float(c0, r0);
                    float r1; Hash_Tchou_2_1_float(c1, r1);
                    float r2; Hash_Tchou_2_1_float(c2, r2);
                    float r3; Hash_Tchou_2_1_float(c3, r3);
                    float bottomOfGrid = lerp(r0, r1, f.x);
                    float topOfGrid = lerp(r2, r3, f.x);
                    float t = lerp(bottomOfGrid, topOfGrid, f.y);
                    return t;
                }
                
                void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
                {
                    float freq, amp;
                    Out = 0.0f;
                    freq = pow(2.0, float(0));
                    amp = pow(0.5, float(3-0));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(1));
                    amp = pow(0.5, float(3-1));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                    freq = pow(2.0, float(2));
                    amp = pow(0.5, float(3-2));
                    Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
                }
                
                void Unity_Subtract_float(float A, float B, out float Out)
                {
                    Out = A - B;
                }
                
                void Unity_Add_float(float A, float B, out float Out)
                {
                    Out = A + B;
                }
                
                void Unity_Lerp_float3(float3 A, float3 B, float3 T, out float3 Out)
                {
                    Out = lerp(A, B, T);
                }
            
            // Custom interpolators pre vertex
            /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
            
            // Graph Vertex
            struct VertexDescription
                {
                    float3 Position;
                    float3 Normal;
                    float3 Tangent;
                };
                
                VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
                {
                    VertexDescription description = (VertexDescription)0;
                    float2 _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2;
                    ShaderGraphFunction_float(_ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2);
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[0];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float = _ShaderGraphFunctionCustomFunction_8d97e51058cd49a9b2dbbed7df3e87b0_PositionOut_0_Vector2[1];
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_B_3_Float = 0;
                    float _Split_5de52f7dd60e458d89f86510edc18cdb_A_4_Float = 0;
                    float4 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4;
                    float3 _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3;
                    float2 _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2;
                    Unity_Combine_float(_Split_5de52f7dd60e458d89f86510edc18cdb_R_1_Float, float(0), _Split_5de52f7dd60e458d89f86510edc18cdb_G_2_Float, float(0), _Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4, _Combine_7520b70c5a554f95ae6a544bfe066b23_RGB_5_Vector3, _Combine_7520b70c5a554f95ae6a544bfe066b23_RG_6_Vector2);
                    float3 _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3;
                    RunProcedural_float(IN.WorldSpacePosition, _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3);
                    float3 _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3;
                    Unity_Add_float3((_Combine_7520b70c5a554f95ae6a544bfe066b23_RGBA_4_Vector4.xyz), _RunProceduralCustomFunction_ca3d3c6676884a7897b58799179f9e62_Out_1_Vector3, _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3);
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[0];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[1];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float = _Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3[2];
                    float _Split_eb7aaba134a64bdda6c084a0fb2e81b7_A_4_Float = 0;
                    float _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float = _WindMovement;
                    float _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float;
                    Unity_Multiply_float_float(IN.TimeParameters.x, _Property_14e6a3fa2edf469fadbff0d91c561b1b_Out_0_Float, _Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float);
                    float2 _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2;
                    Unity_TilingAndOffset_float((_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3.xy), float2 (1, 1), (_Multiply_a88b264134c64558a0de1755004bc5a3_Out_2_Float.xx), _TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2);
                    float _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float;
                    Unity_SimpleNoise_Deterministic_float(_TilingAndOffset_e4889d5d06074fa1b365f11bff66785c_Out_3_Vector2, float(5), _SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float);
                    float _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float;
                    Unity_Subtract_float(_SimpleNoise_3f7ea67ea94842c1a6aa6027b4302d00_Out_2_Float, float(0.3), _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float);
                    float _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float;
                    Unity_Add_float(_Split_eb7aaba134a64bdda6c084a0fb2e81b7_R_1_Float, _Subtract_5e9c2f4343c345e590ba323dce6251e4_Out_2_Float, _Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float);
                    float4 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4;
                    float3 _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3;
                    float2 _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2;
                    Unity_Combine_float(_Add_0814576407e349e3bf41c1e3da600c10_Out_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_G_2_Float, _Split_eb7aaba134a64bdda6c084a0fb2e81b7_B_3_Float, float(0), _Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4, _Combine_c25786dec2ce4f82a133eec856cb46c1_RGB_5_Vector3, _Combine_c25786dec2ce4f82a133eec856cb46c1_RG_6_Vector2);
                    float4 _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4 = IN.uv0;
                    float _Split_f86eee75c94341269ed686eaa39b96a4_R_1_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[0];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[1];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_B_3_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[2];
                    float _Split_f86eee75c94341269ed686eaa39b96a4_A_4_Float = _UV_8405ab957eba4ee598a628ed49b3b91e_Out_0_Vector4[3];
                    float3 _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3;
                    Unity_Lerp_float3(_Add_ac7d999d329241bb8677dc94ca13b803_Out_2_Vector3, (_Combine_c25786dec2ce4f82a133eec856cb46c1_RGBA_4_Vector4.xyz), (_Split_f86eee75c94341269ed686eaa39b96a4_G_2_Float.xxx), _Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3);
                    float3 _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3 = TransformWorldToObject(_Lerp_c99d4439d35642f79484d7eecae570e2_Out_3_Vector3.xyz);
                    description.Position = _Transform_fdb4252e47cc4ba9aacab0fb03e03d6d_Out_1_Vector3;
                    description.Normal = IN.ObjectSpaceNormal;
                    description.Tangent = IN.ObjectSpaceTangent;
                    return description;
                }
            
            // Custom interpolators, pre surface
            #ifdef FEATURES_GRAPH_VERTEX
            Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
            {
            return output;
            }
            #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
            #endif
            
            // Graph Pixel
            struct SurfaceDescription
                {
                    float3 BaseColor;
                };
                
                SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
                {
                    SurfaceDescription surface = (SurfaceDescription)0;
                    UnityTexture2D _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D = UnityBuildTexture2DStructNoScale(_Texture2D);
                    float4 _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4 = SAMPLE_TEXTURE2D(_Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.tex, _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.samplerstate, _Property_36713895feed4586a4bf1c9289d8d574_Out_0_Texture2D.GetTransformedUV(IN.uv0.xy) );
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_R_4_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.r;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_G_5_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.g;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_B_6_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.b;
                    float _SampleTexture2D_be928d0d4d41499789908155c0090805_A_7_Float = _SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.a;
                    surface.BaseColor = (_SampleTexture2D_be928d0d4d41499789908155c0090805_RGBA_0_Vector4.xyz);
                    return surface;
                }
            
            // --------------------------------------------------
            // Build Graph Inputs
            #ifdef HAVE_VFX_MODIFICATION
            #define VFX_SRP_ATTRIBUTES Attributes
            #define VFX_SRP_VARYINGS Varyings
            #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
            #endif
            VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
                {
                    VertexDescriptionInputs output;
                    ZERO_INITIALIZE(VertexDescriptionInputs, output);
                
                    output.ObjectSpaceNormal =                          input.normalOS;
                    output.ObjectSpaceTangent =                         input.tangentOS.xyz;
                    output.ObjectSpacePosition =                        input.positionOS;
                    output.WorldSpacePosition =                         TransformObjectToWorld(input.positionOS);
                    output.uv0 =                                        input.uv0;
                    output.TimeParameters =                             _TimeParameters.xyz;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                
                    return output;
                }
                
            SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
                {
                    SurfaceDescriptionInputs output;
                    ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
                
                #ifdef HAVE_VFX_MODIFICATION
                #if VFX_USE_GRAPH_VALUES
                    uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
                    /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
                #endif
                    /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
                
                #endif
                
                    
                
                
                
                
                
                
                    #if UNITY_UV_STARTS_AT_TOP
                    #else
                    #endif
                
                
                    output.uv0 = input.texCoord0;
                #if UNITY_ANY_INSTANCING_ENABLED
                #else // TODO: XR support for procedural instancing because in this case UNITY_ANY_INSTANCING_ENABLED is not defined and instanceID is incorrect.
                #endif
                #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
                #else
                #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                #endif
                #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
                
                        return output;
                }
                
            
            // --------------------------------------------------
            // Main
            
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/SelectionPickingPass.hlsl"
            
            // --------------------------------------------------
            // Visual Effect Vertex Invocations
            #ifdef HAVE_VFX_MODIFICATION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
            #endif
            
            ENDHLSL
            }
        }
        CustomEditor "UnityEditor.ShaderGraph.GenericShaderGraphMaterialGUI"
        CustomEditorForRenderPipeline "UnityEditor.ShaderGraphUnlitGUI" "UnityEngine.Rendering.Universal.UniversalRenderPipelineAsset"
        FallBack "Hidden/Shader Graph/FallbackError"
    }