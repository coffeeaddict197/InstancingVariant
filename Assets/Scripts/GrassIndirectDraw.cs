using System;
using Unity.Collections;
using Unity.Mathematics.Geometry;
using UnityEngine;
using UnityEngine.Rendering;
using Random = UnityEngine.Random;

namespace Coffeeholic.Demos
{
    class GrassIndirectDraw : GrassSpawnerBase
    {

        [SerializeField] private Material _glassMaterial;
        [SerializeField] private Mesh _grassMesh;
        
        private ComputeBuffer _grassBuffer;
        
        
        // config cho render (chứa material, shadow options..)
        RenderParams _grassRenderParams;
        //  bound cho các object.
        Bounds _grassBounds;
        // Mảng lưu trữ vị trí (2D: x, y) của từng cụm cỏ.
        NativeArray<Vector2> _grassPosition;        
        
        public override void Init(Vector2 fieldSize)
        {
            int width = Mathf.FloorToInt(fieldSize.x);
            int height = Mathf.FloorToInt(fieldSize.y);
            _grassPosition = new NativeArray<Vector2>(width * height, Allocator.Persistent);
            for (var i = 0; i < fieldSize.x; i++) {
                for (var j = 0; j < fieldSize.y; j++) {
                    Vector2 rdPos = new Vector2(Random.Range(-fieldSize.x/10, fieldSize.x/10),Random.Range(-fieldSize.y/10, fieldSize.y/10));
                    _grassPosition[i * height + j] = rdPos;//new Vector2(rdPos.x, rdPos.z);
                }
            }

            _grassBounds = new Bounds(Vector3.zero, new Vector3(fieldSize.x,0,fieldSize.y));
            _grassRenderParams = new RenderParams(_glassMaterial);;
            _grassRenderParams.worldBounds = _grassBounds;
            _grassRenderParams.shadowCastingMode = ShadowCastingMode.Off;


            _grassBuffer = new ComputeBuffer(_grassPosition.Length, sizeof(float) * 2);
            _grassBuffer.SetData(_grassPosition);
            var propertyToID = Shader.PropertyToID("PositionsBuffer");
            this._glassMaterial.SetBuffer(propertyToID,_grassBuffer);
            
        }

        private void Update()
        {
            Graphics.RenderMeshPrimitives(this._grassRenderParams,
                this._grassMesh,
                0,
                this._grassPosition.Length
                );
        }

        private void OnDestroy()
        {
            this._grassPosition.Dispose();
        }
    }

}