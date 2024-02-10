'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';
const RESOURCES = {
  "assets/AssetManifest.json": "f5e126098ef9b1e109c7d4dd429dda3f",
"assets/assets/fonts/WorkSans-Bold.ttf": "1fed2d8028f8f5356cbecedb03427405",
"assets/assets/fonts/WorkSans-Medium.ttf": "488b6f72b6183415e7a20aafa803a0c8",
"assets/assets/fonts/WorkSans-Regular.ttf": "30be604d29fd477c201fb1d6e668eaeb",
"assets/assets/fonts/WorkSans-SemiBold.ttf": "6f8da6d25c25d58ef3ec1c8b7c0e69c3",
"assets/assets/images/app-icon-white.png": "66fe44bea26ac0cf957347fce43aa802",
"assets/assets/images/app-icon.png": "00b00378d754e192d678392d3e40b28e",
"assets/assets/images/boost.svg": "c9d3abb9b7789158fd6c63d0a00434d1",
"assets/assets/images/city.png": "72fd5318a6012e8b8b72addafe6bf9d1",
"assets/assets/images/close_window.svg": "023e031de9f95c37f7b24e4008fe9ff1",
"assets/assets/images/good.png": "75a4dfff5d3fce36ef363e7c6d380196",
"assets/assets/images/hazardous.png": "d4ee2c8e367425eff861382ded015601",
"assets/assets/images/health_mask.svg": "ce921ce54eea15ec8f9dd283325c9e17",
"assets/assets/images/health_sport.svg": "d71c7b6e1b0a5414ad771dc7c556b210",
"assets/assets/images/home_away.svg": "09c7db66ca8bc0b7c3d0801984bcbee0",
"assets/assets/images/home_icon.svg": "979bd140bc5e89147eb0562589d17e83",
"assets/assets/images/modarate.png": "89e9ffe3ceeb4972442e73a75c4cc5f9",
"assets/assets/images/nojaan-white.png": "dd96755864b655a5847d38d12f43ec32",
"assets/assets/images/nojaan.png": "2f3cb2a1a2a82d9d4e39615cebcf2e7a",
"assets/assets/images/nojaan.svg": "dd455a3aabf434a42db638cac88eeaf1",
"assets/assets/images/no_excercise.svg": "17a12f80755264c60d2f80284d85fd6d",
"assets/assets/images/open_window.svg": "e13c2a08ab711a80f7ef1a7ca1fbea3f",
"assets/assets/images/profile_icon.svg": "fef9caaaeeb96dcc90ce952bd862b928",
"assets/assets/images/save-energy.svg": "015a7fcc29ef3707fca734d1c4c8cff8",
"assets/assets/images/sensitive.png": "8e40e3b9f60f5b813c3804d08f5ab37f",
"assets/assets/images/sensor_icon.svg": "0f6f248b2d7d51c261137182a1ed8ea8",
"assets/assets/images/sleep.svg": "1cbbf8dd5d1e4ed46b9bed71455bf92a",
"assets/assets/images/splash.png": "6066947c2884ce1f46815d37f2ace3cd",
"assets/assets/images/tablet_navigation.svg": "809f5e5622e43fe0acb5f860f731a887",
"assets/assets/images/temperature.svg": "15bf27f78241e0517f15e3929e4d7ec0",
"assets/assets/images/unhealthy.png": "e235d53d4372aa76dab77e9c673fd260",
"assets/assets/images/unit_icon.svg": "5037b47ccee1afb6c33dd6c7cda41d4b",
"assets/assets/images/uv_lamp.svg": "ce7ed0ca40a496027f6d7c235d88f347",
"assets/assets/images/very_unhealthy.png": "d71f8d52db666c97f08022699ad83d4d",
"assets/assets/images/water.svg": "ff9cf1cc03e509d99454b513f00edd0d",
"assets/assets/savedStateCity.json": "d21d1fed6c0143691eedaba171abc252",
"assets/FontManifest.json": "6336f79064df0c6c3fa0b53d489203f1",
"assets/fonts/MaterialIcons-Regular.otf": "e7069dfd19b331be16bed984668fe080",
"assets/NOTICES": "060acb6e5516b6f7945ed60b0684477d",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "6d342eb68f170c97609e9da345464e5e",
"assets/packages/weather_icons/lib/fonts/weathericons-regular-webfont.ttf": "4618f0de2a818e7ad3fe880e0b74d04a",
"canvaskit/canvaskit.js": "97937cb4c2c2073c968525a3e08c86a3",
"canvaskit/canvaskit.wasm": "3de12d898ec208a5f31362cc00f09b9e",
"canvaskit/profiling/canvaskit.js": "c21852696bc1cc82e8894d851c01921a",
"canvaskit/profiling/canvaskit.wasm": "371bc4e204443b0d5e774d64a046eb99",
"favicon.png": "ed20c2081f27ee0c561af72544ad1180",
"flutter.js": "1cfe996e845b3a8a33f57607e8b09ee4",
"icons/Icon-192.png": "b240f235055af276d4ad9f4139093132",
"icons/Icon-512.png": "420be723108e431efe92bf9cad2f3da9",
"index.html": "1b97fba2042f965e5c97b603daca71ff",
"/": "1b97fba2042f965e5c97b603daca71ff",
"main.dart.js": "484f6c42ab86d23ead7d93dc22d7e326",
"manifest.json": "11cfb38566d88c7b75590fd50ed32e24",
"splash/img/dark-1x.png": "6903723852ed0e311d6ec3960e1a17b3",
"splash/img/dark-2x.png": "d396870e0b4976db587f5d5389af53b0",
"splash/img/dark-3x.png": "6f7419d97ee97807d507d97762ce5c3e",
"splash/img/dark-4x.png": "c6e66855220046be8693eaee6a4e21c5",
"splash/img/light-1x.png": "6903723852ed0e311d6ec3960e1a17b3",
"splash/img/light-2x.png": "d396870e0b4976db587f5d5389af53b0",
"splash/img/light-3x.png": "6f7419d97ee97807d507d97762ce5c3e",
"splash/img/light-4x.png": "c6e66855220046be8693eaee6a4e21c5",
"splash/splash.js": "123c400b58bea74c1305ca3ac966748d",
"splash/style.css": "2e6df68c18efc965e0beb1b72c5b4ae9",
"version.json": "5830a585c85c3819d2b78cb43cae2b45"
};

// The application shell files that are downloaded before a service worker can
// start.
const CORE = [
  "main.dart.js",
"index.html",
"assets/AssetManifest.json",
"assets/FontManifest.json"];
// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});

// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});

// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});

self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});

// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}

// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
