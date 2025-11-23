Shader "Unlit/Lesson7_SlimeBody"
{
    Properties
    {
        [Header(Base Colors)]
        _BaseColor("Edge Color", Color) = (0,0.8,1,1)
        _CoreColor("Core Color", Color) = (0,0.1,0.4,1)

        [Header(Reflection)]
        _MatCap("Shiny Texture", 2D) = "white" {}
        _ReflectionStrength("Reflection Power",Range(0,5)) = 1
        _ReflectionContrast("Reflection Contrast", Range(0, 20)) = 1

        [Header(Rim Core)]
        _RimPower("Core Size", Range(0.1,5)) = 2

        [Header(Animation)]
        _Speed("Wobble Speed", Float) = 2
        _Amplitude("Wobble Amount", Float) = 0.1
        _Frequency("Wobble Frequency", Float) = 3
        _Frequencyx("Wobble Frequencyx", Float) = 3
        _NoiseTex("Noise Texture", 2D) = "white" {}

    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Name "SlimeBody"
            Cull Back

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
            };

            struct Varyings
            {
                float2 matcapUV : TEXCOORD0;
                float4 positionHCS : SV_POSITION;
                float3 normalWS : TEXCOORD1;
                float3 positionWS : TEXCOORD2;
                float movement : TEXCOORD3;
            };

            float4 _BaseColor;
            float4 _CoreColor;
            TEXTURE2D(_MatCap); SAMPLER(sampler_MatCap);
            float _ReflectionStrength;
            float _ReflectionContrast;
            float _RimPower;
            float _Speed;
            float _Amplitude;
            float _Frequency;
            float _Frequencyx;
            TEXTURE2D(_NoiseTex); SAMPLER(sampler_NoiseTex);

            Varyings vert (Attributes IN)
            {
                Varyings OUT;
                 float time = _Time.y * _Speed;
                

                
                float3 position = IN.positionOS.xyz;
                float bulge = sin(IN.normalOS.y * 4 + _Time.y * _Speed) * _Amplitude;
                position.xz *= 1.0 + bulge;
                position.y  *= 1.0 - bulge * 0.5;
                float bounce = sin(time);
                float movement = bounce * _Frequency;
                OUT.movement = movement;

                float squash = 1.0 - (movement * 0.5);
                float stretch = 1.0 + movement;

                position.y *= stretch;
                position.xz *= squash;
                float3 wobblingPos = position;


                VertexPositionInputs positionInputs = GetVertexPositionInputs(wobblingPos);
                OUT.positionHCS = positionInputs.positionCS;
                OUT.positionWS = positionInputs.positionWS;

                OUT.normalWS = TransformObjectToWorldNormal(IN.normalOS);

                float3 normalVS = TransformWorldToViewNormal(OUT.normalWS, true);
                OUT.matcapUV = (normalVS.xy * 0.5) + 0.5;
                return OUT;
            }

            half4 frag (Varyings IN) : SV_Target
            {
                float3 viewDir = normalize(_WorldSpaceCameraPos - IN.positionWS);
                float NdotV = saturate(dot(IN.normalWS, viewDir));

                float coreFactor = pow(NdotV, _RimPower);

                float4 bodyColor = lerp(_BaseColor, _CoreColor, coreFactor);

                float brightness = 1.0 + IN.movement * _Frequencyx;

                float3 finalBodyColor = bodyColor.rgb * brightness;

                float4 reflection = SAMPLE_TEXTURE2D(_MatCap, sampler_MatCap, IN.matcapUV);
                float3 sharpReflection = pow(reflection.rgb, _ReflectionContrast + brightness);

                return half4(bodyColor.rgb + (sharpReflection * _ReflectionStrength), 1);
            }
            ENDHLSL
        }
    }
}

//Vertical Squash + Stretch (Basic Slime Bounce)
// float time = _Time.y * _Speed;
//                 float bounce = sin(time);
//                 float movement = bounce * _Amplitude;

//                 float squash = 1.0 - (movement * 0.5);
//                 float stretch = 1.0 + movement;
//                 float3 position = IN.positionOS.xyz;
//                 position.y *= stretch;
//                 position.xz *= squash;
//                 float3 wobblingPos = position;

// Perlin Noise Wobble
// float n = sin(dot(IN.normalOS.xy, float2(12.9898, 78.233)) * 43758.5453 + time);
//                 float deform = (n - 0.5) * _Amplitude;
               
//                 float3 wobblingPos = IN.positionOS.xyz + (IN.normalOS * deform);
