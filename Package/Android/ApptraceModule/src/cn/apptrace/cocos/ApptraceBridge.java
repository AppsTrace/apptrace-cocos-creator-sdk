package cn.apptrace.cocos;

import android.app.Activity;
import android.content.Intent;
import android.text.TextUtils;
import android.util.Log;

import org.json.JSONObject;

import com.cocos.lib.JsbBridgeWrapper;
import com.queyuan.apptracesdk.AppData;
import com.queyuan.apptracesdk.Configuration;
import com.queyuan.apptracesdk.AppTrace;
import com.queyuan.apptracesdk.listener.AppInstallListener;
import com.queyuan.apptracesdk.listener.AppWakeUpListener;

public class ApptraceBridge {
    private static final String TAG = "ApptraceBridge";
    private static final String KEY_CODE = "code";
    private static final String KEY_MSG = "msg";
    private static final String KEY_PARAMSDATA = "paramsData";
    private static final String INSTALL_EVENT = "installEvent";
    private static final String WAKEUP_EVENT = "wakeUpEvent";

    private static boolean hasInit = false;
    private static AppData cacheWakeUpData = null;
    private static boolean hasRegisterWakeUp = false;

    public static void initSDK(Activity activity, boolean enableClipboard) {
        if (activity == null || hasInit) {
            return;
        }
        ThreadUtils.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                Configuration configuration = new Configuration();
                configuration.setEnableClipboard(enableClipboard);
                // 把此处的appKey替换为管理平台分配的key
                // configuration.setAppKey("se3wx47bse");

                AppTrace.init(activity.getApplicationContext(), configuration);
                hasInit = true;

                addScriptEventListeners();
            }
        });
    }

    private static void addScriptEventListeners() {
        JsbBridgeWrapper.getInstance().addScriptEventListener("getInstall", new JsbBridgeWrapper.OnScriptEventListener() {
            @Override
            public void onScriptEvent(String arg) {
                ApptraceBridge.getInstall();
            }
        });

        JsbBridgeWrapper.getInstance().addScriptEventListener("registerWakeUp", new JsbBridgeWrapper.OnScriptEventListener() {
            @Override
            public void onScriptEvent(String arg) {
                ApptraceBridge.registerWakeUp();
            }
        });
    }

    public static void registerWakeUp() {
        ThreadUtils.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                if (!hasInit) {
                    Log.e(TAG, "Apptrace not init!");
                    return;
                }

                hasRegisterWakeUp = true;

                if (cacheWakeUpData != null) {
                    AppData appData = cacheWakeUpData;
                    String result = _parseToResult(
                            200,
                            "Success",
                            appData.getParams());
                    _dispatchEventToScript(WAKEUP_EVENT, result);

                    cacheWakeUpData = null;
                }
            }
        });
    }

    public static void getWakeUp(Intent intent) {
        ThreadUtils.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                if (!hasInit) {
                    Log.e(TAG, "Apptrace not init!");
                    return;
                }

                AppTrace.getWakeUp(intent, new AppWakeUpListener() {
                    @Override
                    public void onWakeUpFinish(AppData appData) {
                        if (appData == null) {
                            return;
                        }

                        if (hasRegisterWakeUp) {
                            String result = _parseToResult(
                                    200,
                                    "Success",
                                    appData.getParams());
                            _dispatchEventToScript(WAKEUP_EVENT, result);

                            cacheWakeUpData = null;
                        } else {
                            cacheWakeUpData = appData;
                        }
                    }
                });
            }
        });
    }

    public static void getInstall() {
        ThreadUtils.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                Log.e(TAG, "Apptrace getInstallTrace did call");

                if (!hasInit) {
                    Log.e(TAG, "Apptrace not init!");
                    return;
                }

                AppTrace.getInstall(new AppInstallListener() {
                    @Override
                    public void onInstallFinish(AppData appData) {
                        Log.i(TAG, "onInstallFinish");

                        if (appData == null) {
                            String result = _parseToResult(-1, "Extract data fail.", "");
                            _dispatchEventToScript(INSTALL_EVENT, result);

                            return;
                        }
                        String result = _parseToResult(200, "Success",
                                appData.getParams());
                        _dispatchEventToScript(INSTALL_EVENT, result);
                    }

                    @Override
                    public void onError(int code, String message) {
                        Log.e(TAG, "onError");

                        String result = _parseToResult(code, message, "");
                        _dispatchEventToScript(INSTALL_EVENT, result);
                    }
                });
            }
        });
    }

    private static String _parseToResult(int code, String msg, String paramsData) {
        JSONObject json = new JSONObject();

        try {
            json.put(KEY_CODE, code);
            json.put(KEY_MSG, msg);
            json.put(KEY_PARAMSDATA, _defaultValue(paramsData));
        } catch (Throwable e) {
            Log.e(TAG, "parseToResult error, " + e.getMessage());
        }

        return json.toString();
    }

    private static String _defaultValue(String str) {
        if (TextUtils.isEmpty(str)) {
            return "";
        }

        return str;
    }

    private static void _dispatchEventToScript(String eventName, String result) {
        Log.d(TAG, "_dispatchEventToScript: " + eventName + ", result: " + result);

        ThreadUtils.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                JsbBridgeWrapper.getInstance().dispatchEventToScript(eventName, result);
            }
        });
    }
}
