using System;
using UnityEngine;

namespace Coffeeholic.Demos
{
    public class GrassManager : MonoBehaviour
    {
        [SerializeField] GrassSpawnerBase _spiderSpawner;
        [SerializeField] Vector2 _fieldSize = new Vector2(1000, 1000);
        private void Start()
        {
            this._spiderSpawner.Init(_fieldSize);
        }
    }

}