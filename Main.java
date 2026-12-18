package ru.nyarlat.cardcalc;
import android.app.Activity;
import android.webkit.WebView;
import android.os.Bundle;
public class Main extends Activity {
 public void onCreate(Bundle b){
 super.onCreate(b);
 WebView w=new WebView(this);
 w.setBackgroundColor(0xff102822);
 w.getSettings().setJavaScriptEnabled(true);
 w.getSettings().setDomStorageEnabled(true);
 w.getSettings().setAllowFileAccess(false);
 w.getSettings().setAllowContentAccess(false);
 setContentView(w);
 w.loadUrl("file:///android_asset/index.html");
 }
}
