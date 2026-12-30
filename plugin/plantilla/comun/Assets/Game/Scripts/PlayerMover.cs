using UnityEngine;

namespace Game
{
    /// <summary>Walks and turns. The camera looks along +Z, so up on the stick is +Z.</summary>
    [RequireComponent(typeof(CharacterController))]
    public sealed class PlayerMover : MonoBehaviour
    {
        private CharacterController _body;

        private void Awake() => _body = GetComponent<CharacterController>();

        public void Step(Vector2 move, RoomConfig config, float seconds)
        {
            var direction = new Vector3(move.x, 0f, move.y);
            _body.Move((direction * config.playerSpeed + Physics.gravity * 0.3f) * seconds);
            if (direction.sqrMagnitude < 0.01f) return;
            transform.rotation = Quaternion.RotateTowards(transform.rotation, Quaternion.LookRotation(direction), config.turnSpeed * seconds);
        }
    }
}
