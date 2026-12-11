using System;
using System.IO;
using System.Linq;
using PerangSarung;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace PerangSarung.Editor
{
    /// <summary>
    /// Generates a clearly labeled developer test arena and build settings.
    /// It does not create final character art or the production Nusantara Island map.
    /// </summary>
    [InitializeOnLoad]
    public static class ProjectBootstrapper
    {
        private const string Root = "Assets/_Project";
        private const string ScenePath = Root + "/Scenes/DeveloperTestArena.unity";
        private const string ToolFolder = Root + "/Data/Loot";

        static ProjectBootstrapper()
        {
            EditorApplication.delayCall += EnsureProjectReady;
        }

        public static void EnsureProjectReady()
        {
            try
            {
                Directory.CreateDirectory(Root + "/Scenes");
                Directory.CreateDirectory(ToolFolder);
                EnsureToolDefinitions();

                if (!File.Exists(ScenePath))
                    CreateDeveloperArena();

                EnsureBuildScene();
                ConfigurePlayerSettings();
                AssetDatabase.SaveAssets();
            }
            catch (Exception exception)
            {
                Debug.LogError("PERANG SARUNG bootstrap failed: " + exception);
                if (Application.isBatchMode)
                    throw;
            }
        }

        private static void EnsureToolDefinitions()
        {
            CreateTool("medical-kit", "Kotak P3K", ToolCategory.Medical, ItemRarity.Common, 2f, 2, 60f,
                "Item pemulihan kesehatan dalam permainan.");
            CreateTool("bandage", "Perban", ToolCategory.Medical, ItemRarity.Common, 0.4f, 5, 20f,
                "Item pemulihan ringan dalam permainan.");
            CreateTool("water-bottle", "Wadah Air", ToolCategory.Recovery, ItemRarity.Common, 0.6f, 3, 15f,
                "Item pendukung pemulihan.");
            CreateTool("backpack", "Tas Tambahan", ToolCategory.Carry, ItemRarity.Uncommon, 1.5f, 1, 0f,
                "Perlengkapan untuk peningkatan kapasitas inventory.");
            CreateTool("compass", "Kompas", ToolCategory.Navigation, ItemRarity.Common, 0.3f, 1, 0f,
                "Alat navigasi.");
            CreateTool("binoculars", "Teropong Pengamatan", ToolCategory.Observation, ItemRarity.Rare, 0.8f, 1, 0f,
                "Alat pengamatan lingkungan.");
            CreateTool("signal-marker", "Penanda Lokasi", ToolCategory.Communication, ItemRarity.Uncommon, 0.2f, 4, 0f,
                "Alat komunikasi lokasi untuk rekan tim.");
            CreateTool("hand-fan", "Kipas Tradisional", ToolCategory.Utility, ItemRarity.Uncommon, 0.5f, 1, 0f,
                "Perlengkapan utility bertema Nusantara.");
            CreateTool("folding-mat", "Tikar Lipat", ToolCategory.Utility, ItemRarity.Rare, 1.2f, 1, 0f,
                "Perlengkapan utility tim.");
            CreateTool("rattan-protector", "Pelindung Anyaman Rotan", ToolCategory.Protection, ItemRarity.Epic, 1.8f, 1, 0f,
                "Perlengkapan perlindungan bergaya tradisional.");
        }

        private static void CreateTool(
            string id, string label, ToolCategory category, ItemRarity rarity,
            float weight, int stack, float effect, string description)
        {
            string path = ToolFolder + "/" + id + ".asset";
            if (AssetDatabase.LoadAssetAtPath<ToolItemDefinition>(path) != null)
                return;

            ToolItemDefinition item = ScriptableObject.CreateInstance<ToolItemDefinition>();
            item.itemId = id;
            item.displayName = label;
            item.category = category;
            item.rarity = rarity;
            item.weight = weight;
            item.maxStack = stack;
            item.effectValue = effect;
            item.description = description;
            AssetDatabase.CreateAsset(item, path);
        }

        private static void CreateDeveloperArena()
        {
            Scene scene = EditorSceneManager.NewScene(
                NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);

            GameObject ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Developer Test Ground — replace with final map art";
            ground.transform.localScale = new Vector3(5f, 1f, 5f);

            CreateBlock("Test Building A", new Vector3(8f, 1.5f, 8f), new Vector3(5f, 3f, 5f));
            CreateBlock("Test Building B", new Vector3(-8f, 1.5f, 10f), new Vector3(4f, 3f, 4f));
            CreateBlock("Test Cover A", new Vector3(5f, 0.8f, -5f), new Vector3(3f, 1.6f, 1f));
            CreateBlock("Test Cover B", new Vector3(-6f, 0.8f, -4f), new Vector3(3f, 1.6f, 1f));

            GameObject player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            player.name = "Local Player — developer test avatar only";
            player.transform.position = new Vector3(0f, 1f, 0f);
            Collider primitiveCollider = player.GetComponent<Collider>();
            if (primitiveCollider != null)
                UnityEngine.Object.DestroyImmediate(primitiveCollider);

            CharacterController characterController = player.AddComponent<CharacterController>();
            characterController.height = 2f;
            characterController.radius = 0.45f;
            PlayerVitals playerVitals = player.AddComponent<PlayerVitals>();
            playerVitals.Configure(MatchMode.Squad, 0);
            player.AddComponent<PlayerInventory>();
            player.AddComponent<ReviveSystem>();
            player.AddComponent<DeveloperPlayerMotor>();

            GameObject teammate = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            teammate.name = "Teammate — developer test target only";
            teammate.transform.position = new Vector3(4f, 1f, 2f);
            PlayerVitals teammateVitals = teammate.AddComponent<PlayerVitals>();
            teammateVitals.Configure(MatchMode.Squad, 0);
            teammate.AddComponent<PlayerInventory>();
            teammate.AddComponent<ReviveSystem>();

            Camera mainCamera = Camera.main;
            if (mainCamera != null)
            {
                mainCamera.transform.position = new Vector3(0f, 7f, -9f);
                DeveloperCameraFollow follow = mainCamera.gameObject.AddComponent<DeveloperCameraFollow>();
                follow.SetTarget(player.transform);
            }

            GameObject zoneObject = new GameObject("Dynamic Safe Zone — developer test");
            DynamicSafeZone zone = zoneObject.AddComponent<DynamicSafeZone>();
            zone.ConfigureDeveloperTestValues(20f, 4f);
            LineRenderer ring = zoneObject.AddComponent<LineRenderer>();
            ring.loop = true;
            ring.useWorldSpace = true;
            ring.widthMultiplier = 0.12f;
            ring.positionCount = 72;
            ring.material = new Material(Shader.Find("Sprites/Default"));
            zone.ZoneLine = ring;
            zone.StartMatch(Vector3.zero);

            CreateTestPickup("medical-kit", new Vector3(2f, 0.6f, 3f));
            CreateTestPickup("bandage", new Vector3(-2f, 0.6f, 3f));
            CreateTestPickup("compass", new Vector3(0f, 0.6f, 5f));

            EditorSceneManager.SaveScene(scene, ScenePath);
            Debug.Log("PERANG SARUNG developer arena created. This scene is for system validation only.");
        }

        private static void CreateBlock(string objectName, Vector3 position, Vector3 scale)
        {
            GameObject block = GameObject.CreatePrimitive(PrimitiveType.Cube);
            block.name = objectName;
            block.transform.position = position;
            block.transform.localScale = scale;
        }

        private static void CreateTestPickup(string itemId, Vector3 position)
        {
            string[] guids = AssetDatabase.FindAssets("t:ToolItemDefinition", new[] { ToolFolder });
            ToolItemDefinition definition = guids
                .Select(guid => AssetDatabase.LoadAssetAtPath<ToolItemDefinition>(AssetDatabase.GUIDToAssetPath(guid)))
                .FirstOrDefault(item => item != null && item.itemId == itemId);

            if (definition == null)
                return;

            GameObject pickup = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            pickup.name = "Loot — " + definition.displayName;
            pickup.transform.position = position;
            pickup.transform.localScale = Vector3.one * 0.55f;

            Collider collider = pickup.GetComponent<Collider>();
            collider.isTrigger = true;

            Rigidbody body = pickup.AddComponent<Rigidbody>();
            body.isKinematic = true;
            body.useGravity = false;

            pickup.AddComponent<LootPickup>().Configure(definition);
        }

        private static void EnsureBuildScene()
        {
            EditorBuildSettingsScene[] current = EditorBuildSettings.scenes;
            if (current.Any(scene => scene.path == ScenePath && scene.enabled))
                return;

            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(ScenePath, true)
            };
        }

        private static void ConfigurePlayerSettings()
        {
            PlayerSettings.productName = "PERANG SARUNG";
            PlayerSettings.companyName = "Vlypz";
            PlayerSettings.SetApplicationIdentifier(
                NamedBuildTarget.Android, "com.vlypz.perangsarung");
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        }

        public static void BuildAndroid()
        {
            EnsureProjectReady();
            if (!File.Exists(ScenePath))
                throw new BuildFailedException("Developer test scene was not generated.");

            EnsureBuildScene();

            BuildPlayerOptions options = new BuildPlayerOptions
            {
                scenes = new[] { ScenePath },
                locationPathName = "build/Android/PERANG-SARUNG-DEBUG.apk",
                target = BuildTarget.Android,
                options = BuildOptions.Development | BuildOptions.AllowDebugging
            };

            Directory.CreateDirectory("build/Android");
            BuildReport report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != BuildResult.Succeeded)
            {
                throw new BuildFailedException(
                    "Android build failed: " + report.summary.result +
                    " — " + report.summary.totalErrors + " error(s).");
            }

            Debug.Log("PERANG SARUNG Android Debug APK: " + options.locationPathName);
        }
    }
}
