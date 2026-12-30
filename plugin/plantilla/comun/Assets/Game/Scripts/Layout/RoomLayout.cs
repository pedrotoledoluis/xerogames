using System;
using UnityEngine;

namespace Game
{
    /// <summary>
    /// Assets/Art/&lt;zone&gt;/layout.json, the contract between art and game. Blender and Unity read the same file.
    /// Metres, Unity axes: X right, Y up, Z away from the camera. An object's position is the middle of its base.
    /// </summary>
    [Serializable]
    public sealed class RoomLayout
    {
        public string zone;
        /// <summary>Optional name of the ModeBuilder. Only a game that mixes types needs it.</summary>
        public string mode;
        public float[] floor;
        public float wallHeight;
        public string floorColor;
        public string wallColor;
        public string ambient;
        public float[] spawn;
        public LayoutCamera camera;
        public LayoutObject[] objects;
        public LayoutLight[] lights;
        /// <summary>The whole file, so that a type can read fields that only it knows.</summary>
        [NonSerialized] public string source;

        public static RoomLayout Parse(string json)
        {
            var layout = JsonUtility.FromJson<RoomLayout>(json);
            if (layout == null || string.IsNullOrEmpty(layout.zone)) throw new FormatException("The layout has no zone.");
            if (layout.floor == null || layout.floor.Length != 2) throw new FormatException("floor needs two numbers: width and depth.");
            if (layout.objects == null || layout.camera == null) throw new FormatException("The layout needs objects and a camera.");
            layout.lights ??= Array.Empty<LayoutLight>();
            layout.source = json;
            return layout;
        }

        public static Vector3 Vector(float[] values)
        {
            if (values == null || values.Length != 3) throw new FormatException("A position or size needs three numbers.");
            return new Vector3(values[0], values[1], values[2]);
        }

        public static Color Color(string hex)
        {
            if (!ColorUtility.TryParseHtmlString(hex, out Color color)) throw new FormatException($"'{hex}' is not a color such as #aabbcc.");
            return color;
        }
    }

    [Serializable]
    public sealed class LayoutCamera
    {
        public float[] position;
        public float pitch;
        public float fieldOfView;
    }

    [Serializable]
    public sealed class LayoutObject
    {
        public string name;
        /// <summary>One of the kinds of Assets/Game/Kinds.</summary>
        public string kind;
        /// <summary>File name of the model without .fbx. Without that file a simple shape is used.</summary>
        public string mesh;
        /// <summary>box, cylinder or sphere.</summary>
        public string shape;
        public float[] position;
        public float yaw;
        public float[] size;
        public string color;
        /// <summary>Optional pattern of the model, such as wood. Simple shapes do not show it.</summary>
        public string texture;
        /// <summary>Only for what walks between two points: the other end.</summary>
        public float[] patrol;
    }

    [Serializable]
    public sealed class LayoutLight
    {
        public string name;
        public float[] position;
        public string color;
        public float intensity;
        public float range;
    }
}
