using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.SceneManagement;

namespace Game.EditorTools
{
    /// <summary>
    /// Generates one scene for every Assets/Art/&lt;zone&gt;/layout.json. Never edit those scenes by hand: they are
    /// written again each time. The config assets are created once and then kept, so tuned values stay.
    /// </summary>
    public static class SceneBuilder
    {
        private const string Root = "Assets/Game";
        private const string PlayerModel = "Assets/Art/Characters/Player.fbx";

        [MenuItem("Game/Rebuild scenes")]
        private static void FromMenu()
        {
            if (EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) BuildAll();
        }

        /// <summary>Also called from the command line by Tools/unity.ps1.</summary>
        public static void BuildAll()
        {
            AssetDatabase.Refresh();
            foreach (string folder in new[] { "Config", "Scenes", "Generated" }) Directory.CreateDirectory($"{Root}/{folder}");
            AssetDatabase.Refresh();

            string[] files = Directory.GetFiles("Assets/Art", "layout.json", SearchOption.AllDirectories).OrderBy(path => path).ToArray();
            if (files.Length == 0) throw new FileNotFoundException("No Assets/Art/<zone>/layout.json was found.");
            LayoutKinds kinds = LayoutKinds.Read();
            List<RoomLayout> layouts = files.Select(path => RoomLayout.Parse(File.ReadAllText(path))).ToList();

            GameConfig game = Config<GameConfig>("Game");
            FillGameConfig(game, layouts);
            var scenes = new List<EditorBuildSettingsScene>();
            foreach (RoomLayout layout in layouts)
            {
                string path = $"{Root}/Scenes/{layout.zone}.unity";
                BuildScene(layout, kinds, game, path);
                scenes.Add(new EditorBuildSettingsScene(path, true));
            }

            EditorBuildSettings.scenes = scenes.ToArray();
            AssetDatabase.SaveAssets();
            Debug.Log($"Scenes generated: {string.Join(", ", layouts.Select(layout => layout.zone))}");
        }

        private static void FillGameConfig(GameConfig game, List<RoomLayout> layouts)
        {
            game.languages = Directory.GetFiles($"{Root}/Text", "*.txt").OrderBy(path => path)
                .Select(path => AssetDatabase.LoadAssetAtPath<TextAsset>(path.Replace('\\', '/'))).ToArray();
            game.zones = layouts.Select(layout => layout.zone).ToArray();
            game.sounds = AssetDatabase.FindAssets("t:AudioClip", new[] { "Assets/Game" }).Select(AssetDatabase.GUIDToAssetPath).OrderBy(path => path)
                .Select(AssetDatabase.LoadAssetAtPath<AudioClip>).ToArray();
            EditorUtility.SetDirty(game);
        }

        private static void BuildScene(RoomLayout layout, LayoutKinds kinds, GameConfig game, string path)
        {
            List<string> problems = kinds.Problems(layout);
            if (problems.Count > 0) throw new InvalidDataException($"{layout.zone}: {string.Join("; ", problems)}");
            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var room = new GameObject("Room").AddComponent<RoomController>();
            room.game = game;
            room.config = Config<RoomConfig>(layout.zone);
            room.zone = layout.zone;
            room.effects = room.gameObject.AddComponent<AudioSource>();
            room.background = room.gameObject.AddComponent<AudioSource>();
            room.effects.playOnAwake = false;
            room.background.playOnAwake = false;

            BuildShell(layout);
            BuildLights(layout);
            BuildCamera(layout.camera);
            room.player = BuildPlayer(RoomLayout.Vector(layout.spawn));
            room.motion = room.player.GetComponent<PlayerMotion>();

            var objects = new List<BuiltObject>();
            foreach (LayoutObject item in layout.objects)
            {
                GameObject body = BuildObject(layout.zone, item, kinds.IsSolid(item.kind));
                objects.Add(new BuiltObject { Item = item, Body = body });
                if (item.kind != "exit") continue;
                room.exit = body.AddComponent<RoomExit>();
                room.exit.renderers = body.GetComponentsInChildren<Renderer>();
                room.exit.openMaterial = Paint("#6fe08a", 1.5f);
            }

            ModeBuilder builder = FindMode(layout);
            room.mode = builder != null ? builder.Build(room, layout, objects) : room.gameObject.AddComponent<WalkMode>();
            room.mode.room = room;
            if (!EditorSceneManager.SaveScene(scene, path)) throw new IOException($"{path} could not be saved.");
        }

        /// <summary>The builder of the type of this room, or null when the game only has the common base.</summary>
        private static ModeBuilder FindMode(RoomLayout layout)
        {
            ModeBuilder[] all = TypeCache.GetTypesDerivedFrom<ModeBuilder>().Where(type => !type.IsAbstract)
                .Select(type => (ModeBuilder)System.Activator.CreateInstance(type)).ToArray();
            if (string.IsNullOrEmpty(layout.mode) && all.Length < 2) return all.FirstOrDefault();
            return all.FirstOrDefault(builder => builder.Name == layout.mode)
                ?? throw new InvalidDataException($"{layout.zone}: \"mode\" must be one of {string.Join(", ", all.Select(builder => builder.Name))}.");
        }

        private static void BuildShell(RoomLayout layout)
        {
            float width = layout.floor[0];
            float depth = layout.floor[1];
            float height = layout.wallHeight;
            const float thick = 0.2f;
            Block("Floor", new Vector3(0f, -thick / 2f, 0f), new Vector3(width, thick, depth), layout.floorColor);
            Block("Wall_Back", new Vector3(0f, height / 2f, (depth + thick) / 2f), new Vector3(width + thick * 2f, height, thick), layout.wallColor);
            Block("Wall_Left", new Vector3(-(width + thick) / 2f, height / 2f, 0f), new Vector3(thick, height, depth), layout.wallColor);
            Block("Wall_Right", new Vector3((width + thick) / 2f, height / 2f, 0f), new Vector3(thick, height, depth), layout.wallColor);
            // The camera looks over the front wall, so that one only stops the player.
            GameObject front = Block("Wall_Front", new Vector3(0f, height / 2f, -(depth + thick) / 2f), new Vector3(width + thick * 2f, height, thick), layout.wallColor);
            Object.DestroyImmediate(front.GetComponent<MeshRenderer>());
        }

        private static GameObject Block(string name, Vector3 center, Vector3 size, string color)
        {
            GameObject block = GameObject.CreatePrimitive(PrimitiveType.Cube);
            block.name = name;
            block.transform.position = center;
            block.transform.localScale = size;
            block.GetComponent<MeshRenderer>().sharedMaterial = Paint(color);
            return block;
        }

        private static void BuildLights(RoomLayout layout)
        {
            RenderSettings.skybox = null;
            RenderSettings.ambientMode = AmbientMode.Flat;
            RenderSettings.ambientLight = RoomLayout.Color(layout.ambient);
            foreach (LayoutLight source in layout.lights)
            {
                var light = new GameObject(source.name).AddComponent<Light>();
                light.type = LightType.Point;
                light.transform.position = RoomLayout.Vector(source.position);
                light.color = RoomLayout.Color(source.color);
                light.intensity = source.intensity;
                light.range = source.range;
                light.shadows = LightShadows.Soft;
            }
        }

        private static void BuildCamera(LayoutCamera view)
        {
            var camera = new GameObject("Main Camera") { tag = "MainCamera" }.AddComponent<Camera>();
            camera.gameObject.AddComponent<AudioListener>();
            camera.transform.SetPositionAndRotation(RoomLayout.Vector(view.position), Quaternion.Euler(view.pitch, 0f, 0f));
            camera.fieldOfView = view.fieldOfView;
            camera.clearFlags = CameraClearFlags.SolidColor;
            camera.backgroundColor = new Color(0.05f, 0.05f, 0.08f);
        }

        private static PlayerMover BuildPlayer(Vector3 spawn)
        {
            var player = new GameObject("Player");
            player.transform.position = spawn;
            var body = player.AddComponent<CharacterController>();
            body.height = 1.2f;
            body.radius = 0.3f;
            // The controller stops this far above the floor, so the capsule starts at the same height and the feet touch.
            body.skinWidth = 0.03f;
            body.center = new Vector3(0f, body.height / 2f + body.skinWidth, 0f);
            body.stepOffset = 0.2f;
            // By default a step under 1 mm is dropped, so at hundreds of pictures per second the character would hardly walk.
            body.minMoveDistance = 0f;

            Transform pivot = new GameObject("Look").transform;
            pivot.SetParent(player.transform, false);
            player.AddComponent<PlayerMotion>().pivot = pivot;

            var model = AssetDatabase.LoadAssetAtPath<GameObject>(PlayerModel);
            GameObject look = model != null ? (GameObject)PrefabUtility.InstantiatePrefab(model) : GameObject.CreatePrimitive(PrimitiveType.Capsule);
            look.name = "Model";
            look.transform.SetParent(pivot, false);
            if (model != null)
            {
                PaintModel(look);
            }
            else
            {
                Object.DestroyImmediate(look.GetComponent<Collider>());
                look.transform.localPosition = new Vector3(0f, 0.6f, 0f);
                look.transform.localScale = new Vector3(0.6f, 0.6f, 0.6f);
                look.GetComponent<MeshRenderer>().sharedMaterial = Paint("#e0b13a");
            }

            return player.AddComponent<PlayerMover>();
        }

        /// <summary>Uses the model when it exists and a simple shape of the same size when it does not.</summary>
        private static GameObject BuildObject(string zone, LayoutObject item, bool solid)
        {
            Vector3 size = RoomLayout.Vector(item.size);
            var holder = new GameObject(item.name);
            holder.transform.SetPositionAndRotation(RoomLayout.Vector(item.position), Quaternion.Euler(0f, item.yaw, 0f));

            var model = AssetDatabase.LoadAssetAtPath<GameObject>($"Assets/Art/{zone}/{item.mesh}.fbx");
            if (model != null)
            {
                var look = (GameObject)PrefabUtility.InstantiatePrefab(model);
                look.transform.SetParent(holder.transform, false);
                PaintModel(look);
            }
            else
            {
                bool cylinder = item.shape == "cylinder";
                PrimitiveType type = cylinder ? PrimitiveType.Cylinder : item.shape == "sphere" ? PrimitiveType.Sphere : PrimitiveType.Cube;
                GameObject shape = GameObject.CreatePrimitive(type);
                Object.DestroyImmediate(shape.GetComponent<Collider>());
                shape.name = "Greybox";
                shape.transform.SetParent(holder.transform, false);
                shape.transform.localPosition = new Vector3(0f, size.y / 2f, 0f);
                // A Unity cylinder is two units high.
                shape.transform.localScale = cylinder ? new Vector3(size.x, size.y / 2f, size.z) : size;
                shape.GetComponent<MeshRenderer>().sharedMaterial = Paint(item.color);
            }

            if (!solid) return holder;
            var box = holder.AddComponent<BoxCollider>();
            box.center = new Vector3(0f, size.y / 2f, 0f);
            box.size = size;
            return holder;
        }

        /// <summary>
        /// The Blender scripts name each material M_rrggbb or M_rrggbb_texture. Painting from that name gives a model exactly
        /// the colour of a simple shape. Materials with another name stay as they were imported.
        /// </summary>
        private static void PaintModel(GameObject model)
        {
            foreach (Renderer part in model.GetComponentsInChildren<Renderer>())
            {
                part.sharedMaterials = part.sharedMaterials.Select(found =>
                {
                    Match name = Regex.Match(found != null ? found.name : string.Empty, @"^M_([0-9a-fA-F]{6})(?:_([a-z]+))?(?:\.\d+)?$");
                    return name.Success ? Paint("#" + name.Groups[1].Value, 0f, name.Groups[2].Value) : found;
                }).ToArray();
            }
        }

        public static Material Paint(string color, float glow = 0f, string texture = "")
        {
            string ending = (texture.Length > 0 ? "_" + texture : string.Empty) + (glow > 0f ? "_Glow" : string.Empty);
            string path = $"{Root}/Generated/M_{color.TrimStart('#')}{ending}.mat";
            var material = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (material != null) return material;
            Shader shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) throw new FileNotFoundException("The URP Lit shader is missing. Check Packages/manifest.json.");
            material = new Material(shader);
            material.SetColor("_BaseColor", RoomLayout.Color(color));
            material.SetFloat("_Smoothness", 0.25f);
            if (texture.Length > 0)
            {
                string image = $"Assets/Art/Textures/T_{texture}.png";
                var map = AssetDatabase.LoadAssetAtPath<Texture2D>(image);
                if (map == null) throw new FileNotFoundException($"{image} is missing. Run Tools/blender/run.py models again.");
                material.SetTexture("_BaseMap", map);
            }

            if (glow > 0f)
            {
                material.EnableKeyword("_EMISSION");
                material.globalIlluminationFlags = MaterialGlobalIlluminationFlags.None;
                material.SetColor("_EmissionColor", RoomLayout.Color(color) * glow);
            }

            AssetDatabase.CreateAsset(material, path);
            return material;
        }

        /// <summary>The config asset with that name. It is created the first time and never overwritten.</summary>
        public static T Config<T>(string name) where T : ScriptableObject
        {
            string path = $"{Root}/Config/{name}.asset";
            var asset = AssetDatabase.LoadAssetAtPath<T>(path);
            if (asset != null) return asset;
            asset = ScriptableObject.CreateInstance<T>();
            AssetDatabase.CreateAsset(asset, path);
            return asset;
        }
    }
}
