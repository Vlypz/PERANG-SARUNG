using UnityEngine;

namespace PerangSarung
{
    /// <summary>
    /// Basic developer-arena movement. Desktop uses keyboard axes; mobile uses a
    /// left-half touch drag. The production touch HUD and animation controller are
    /// separate milestones.
    /// </summary>
    [RequireComponent(typeof(CharacterController))]
    public sealed class DeveloperPlayerMotor : MonoBehaviour
    {
        [SerializeField, Min(0.5f)] private float moveSpeed = 5f;
        [SerializeField, Min(0f)] private float gravity = -18f;
        [SerializeField] private Transform viewTransform;

        private CharacterController controller;
        private Vector2 touchOrigin;
        private int movementFingerId = -1;
        private Vector2 touchMove;
        private float verticalVelocity;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
            if (viewTransform == null && Camera.main != null)
                viewTransform = Camera.main.transform;
        }

        private void Update()
        {
            Vector2 input = new Vector2(Input.GetAxisRaw("Horizontal"), Input.GetAxisRaw("Vertical"));
            ReadMobileMovement(ref input);
            input = Vector2.ClampMagnitude(input, 1f);

            Vector3 forward = viewTransform != null ? viewTransform.forward : Vector3.forward;
            Vector3 right = viewTransform != null ? viewTransform.right : Vector3.right;
            forward.y = 0f;
            right.y = 0f;
            forward.Normalize();
            right.Normalize();

            Vector3 horizontal = (forward * input.y + right * input.x) * moveSpeed;
            if (controller.isGrounded && verticalVelocity < 0f)
                verticalVelocity = -2f;

            verticalVelocity += gravity * Time.deltaTime;
            Vector3 velocity = horizontal + Vector3.up * verticalVelocity;
            controller.Move(velocity * Time.deltaTime);
        }

        private void ReadMobileMovement(ref Vector2 input)
        {
            if (Input.touchCount == 0)
            {
                movementFingerId = -1;
                touchMove = Vector2.zero;
                return;
            }

            for (int i = 0; i < Input.touchCount; i++)
            {
                Touch touch = Input.GetTouch(i);

                if (touch.phase == TouchPhase.Began &&
                    touch.position.x < Screen.width * 0.48f &&
                    movementFingerId < 0)
                {
                    movementFingerId = touch.fingerId;
                    touchOrigin = touch.position;
                }

                if (touch.fingerId != movementFingerId)
                    continue;

                if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled)
                {
                    movementFingerId = -1;
                    touchMove = Vector2.zero;
                }
                else
                {
                    touchMove = Vector2.ClampMagnitude(
                        (touch.position - touchOrigin) / 110f, 1f);
                    input = touchMove;
                }
            }
        }
    }

    public sealed class DeveloperCameraFollow : MonoBehaviour
    {
        [SerializeField] private Transform target;
        [SerializeField] private Vector3 offset = new Vector3(0f, 6f, -8f);
        [SerializeField, Min(0.1f)] private float smoothing = 8f;

        public void SetTarget(Transform newTarget)
        {
            target = newTarget;
        }

        private void LateUpdate()
        {
            if (target == null)
                return;

            Vector3 desired = target.position + target.TransformDirection(offset);
            transform.position = Vector3.Lerp(transform.position, desired, smoothing * Time.deltaTime);
            transform.LookAt(target.position + Vector3.up * 1.2f);
        }
    }
}
