using UnityEditor;

namespace Game.EditorTools
{
    /// <summary>Import rules for everything in Assets/Art, so no one has to click through import settings.</summary>
    public sealed class ArtImporter : AssetPostprocessor
    {
        private void OnPreprocessModel()
        {
            if (!assetPath.StartsWith("Assets/Art/")) return;
            var importer = (ModelImporter)assetImporter;
            importer.importCameras = false;
            importer.importLights = false;
            // The Blender scripts already export metres and Unity axes.
            importer.globalScale = 1f;
            importer.useFileScale = true;
            importer.bakeAxisConversion = false;
            importer.materialImportMode = ModelImporterMaterialImportMode.ImportViaMaterialDescription;
        }

        private void OnPreprocessTexture()
        {
            if (assetPath.StartsWith("Assets/Art/") && assetPath.EndsWith("_Normal.png"))
            {
                ((TextureImporter)assetImporter).textureType = TextureImporterType.NormalMap;
            }
        }
    }
}
