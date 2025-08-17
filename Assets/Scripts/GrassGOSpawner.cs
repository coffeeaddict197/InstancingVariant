using UnityEngine;

namespace Coffeeholic.Demos
{
    public class GrassGOSpawner : GrassSpawnerBase
    {
        [SerializeField] GameObject _spiderPrefab;
        public override void Init(Vector2 fieldSize)
        {
            for (var i = 0; i < fieldSize.x; i++) {
                for (var j = 0; j < fieldSize.y; j++) {
                    Vector3 ranomPos = new Vector3(Random.Range(-fieldSize.x/10, fieldSize.x/10),0,Random.Range(-fieldSize.y/10, fieldSize.y/10));
                    Instantiate(_spiderPrefab,
                        ranomPos, Quaternion.identity,this.transform);
                }
            }

        }
    }

}