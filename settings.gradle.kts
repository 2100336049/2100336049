pluginManagement {
    repositories {
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        google {
            content {
                includeGroupByRegex("com\\.android.*")
                includeGroupByRegex("com\\.google.*")
                includeGroupByRegex("androidx.*")
            }
        }
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        // 国内优先：dl.google.com 拉取 ML Kit 大 AAR 经常超时，先走阿里云 Google 镜像。
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        google()
        mavenCentral()
        // Sherpa-Onnx 只发布在 aliyun / jitpack 镜像上
        maven { url = uri("https://maven.aliyun.com/repository/public") }
        maven { url = uri("https://jitpack.io") }
    }
}

rootProject.name = "DragonAssistant"
include(":app")
