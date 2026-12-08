#!/bin/bash
set -e
P=apkproj
J=$P/app/src/main/java/com/narendra/niftydirection
mkdir -p $J $P/app/src/main/assets $P/app/src/main/res/drawable
cp index.html $P/app/src/main/assets/index.html

cat > $P/settings.gradle <<'EOF'
pluginManagement {
  repositories {
    google()
    mavenCentral()
    gradlePluginPortal()
  }
}
dependencyResolutionManagement {
  repositories {
    google()
    mavenCentral()
  }
}
rootProject.name = 'NiftyDirection'
include ':app'
EOF

cat > $P/build.gradle <<'EOF'
plugins {
  id 'com.android.application' version '8.5.2' apply false
}
EOF

cat > $P/app/build.gradle <<'EOF'
plugins {
  id 'com.android.application'
}
android {
  namespace 'com.narendra.niftydirection'
  compileSdk 34
  defaultConfig {
    applicationId 'com.narendra.niftydirection'
    minSdk 21
    targetSdk 34
    versionCode 1
    versionName '1.0'
  }
  compileOptions {
    sourceCompatibility JavaVersion.VERSION_17
    targetCompatibility JavaVersion.VERSION_17
  }
}
EOF

cat > $P/app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <application
      android:label="Nifty Direction"
      android:icon="@drawable/ic_launcher"
      android:theme="@android:style/Theme.DeviceDefault.NoActionBar">
    <activity
        android:name=".MainActivity"
        android:exported="true"
        android:configChanges="orientation|screenSize|keyboardHidden">
      <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
    </activity>
  </application>
</manifest>
EOF

cat > $P/app/src/main/res/drawable/ic_launcher.xml <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
  <path android:fillColor="#0F1115" android:pathData="M0,0h108v108h-108z"/>
  <path android:fillColor="#16A34A" android:pathData="M30,50h10v28h-10z M49,36h10v36h-10z M68,26h10v30h-10z"/>
</vector>
EOF

cat > $J/MainActivity.java <<'EOF'
package com.narendra.niftydirection;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

public class MainActivity extends Activity {
  private WebView web;
  private ValueCallback<Uri[]> cb;

  @Override
  protected void onCreate(Bundle b) {
    super.onCreate(b);
    web = new WebView(this);
    setContentView(web);
    WebSettings s = web.getSettings();
    s.setJavaScriptEnabled(true);
    s.setDomStorageEnabled(true);
    web.setWebViewClient(new WebViewClient());
    web.setWebChromeClient(new WebChromeClient() {
      @Override
      public boolean onShowFileChooser(WebView w, ValueCallback<Uri[]> c, FileChooserParams p) {
        if (cb != null) cb.onReceiveValue(null);
        cb = c;
        Intent i = new Intent(Intent.ACTION_GET_CONTENT);
        i.addCategory(Intent.CATEGORY_OPENABLE);
        i.setType("*/*");
        startActivityForResult(Intent.createChooser(i, "File chuno"), 1);
        return true;
      }
    });
    web.loadUrl("file:///android_asset/index.html");
  }

  @Override
  protected void onActivityResult(int r, int c, Intent d) {
    if (r == 1 && cb != null) {
      Uri[] u = (c == RESULT_OK && d != null && d.getData() != null) ? new Uri[]{d.getData()} : null;
      cb.onReceiveValue(u);
      cb = null;
    }
    super.onActivityResult(r, c, d);
  }

  @Override
  public void onBackPressed() {
    if (web.canGoBack()) web.goBack();
    else super.onBackPressed();
  }
}
EOF
echo "project ready"
