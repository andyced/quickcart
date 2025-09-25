import org.gradle.api.tasks.Delete

// Repos para todos los módulos
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Directorio de build FUERA de OneDrive (usa %LOCALAPPDATA%)
val externalBuildDir = run {
    val lad = System.getenv("LOCALAPPDATA")
    if (lad != null && lad.isNotBlank()) {
        // Ruta fuera de OneDrive (Windows)
        file("$lad/quickcart-build")
    } else {
        // Fallback a la carpeta build por defecto
        layout.buildDirectory.get().asFile
    }
}

// Aplica el directorio de build externo al root
layout.buildDirectory.set(externalBuildDir)

// Cada subproyecto construye dentro del directorio del root, en su propia subcarpeta
subprojects {
    layout.buildDirectory.set(rootProject.layout.buildDirectory.dir(name))

    // Asegura que :app se configure primero si otros dependen de él
    if (path != ":app") {
        evaluationDependsOn(":app")
    }
}

// Tarea clean
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
