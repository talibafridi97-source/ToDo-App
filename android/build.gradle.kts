allprojects {
    repositories {
        google()
        mavenCentral()
    }

    // ✅ Ye block missing artifacts aur version conflicts hal kar dega
    configurations.all {
        resolutionStrategy.eachDependency {
            if (requested.group == "androidx.annotation" && requested.name == "annotation-experimental") {
                useVersion("1.4.1") // Stable version that actually exists
            }
            if (requested.group == "androidx.annotation" && requested.name == "annotation") {
                useVersion("1.8.0")
            }
            if (requested.group == "androidx.core") {
                useVersion("1.13.1")
            }
            if (requested.group == "androidx.activity") {
                useVersion("1.9.3")
            }
            if (requested.group == "androidx.lifecycle") {
                useVersion("2.8.4")
            }
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
