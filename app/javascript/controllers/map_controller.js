import { Controller } from "@hotwired/stimulus"

let mapsPromise

function loadGoogleMaps(apiKey) {
  if (window.google?.maps?.importLibrary) return Promise.resolve()
  mapsPromise ??= new Promise((resolve, reject) => {
    window.__initGoogleMaps = resolve
    const script = document.createElement("script")
    script.src = `https://maps.googleapis.com/maps/api/js?key=${encodeURIComponent(apiKey)}&loading=async&callback=__initGoogleMaps`
    script.async = true
    script.onerror = reject
    document.head.appendChild(script)
  })
  return mapsPromise
}

export default class extends Controller {
  static values = {
    apiKey: String,
    lat: { type: Number, default: 35.681236 },  // 仮の初期位置（東京駅）
    lng: { type: Number, default: 139.767125 },
    zoom: { type: Number, default: 14 }
  }

  async connect() {
    try {
      await loadGoogleMaps(this.apiKeyValue)
      const { Map } = await google.maps.importLibrary("maps")
      this.map = new Map(this.element, {
        center: { lat: this.latValue, lng: this.lngValue },
        zoom: this.zoomValue,
        gestureHandling: "greedy" // スマホで1本指で動かせるようにする
      })
    } catch (e) {
      this.element.textContent = "地図を読み込めませんでした"
      console.error(e)
    }
  }
}
