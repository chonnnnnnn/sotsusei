import { Controller } from "@hotwired/stimulus"

// 投稿フォームの「お店の場所」欄を担当するコントローラー
// 店名で検索 → 候補を選ぶ → 住所・緯度・経度・place_id を隠し項目に入れる
export default class extends Controller {
  // HTML側の data-place-autocomplete-target="〇〇" とつながる
  static targets = ["container", "address", "latitude", "longitude", "placeId", "selected"]

  // 画面にこの部分が表示されたときに動く
  async connect() {
    // Google Mapsの読み込みに失敗していたら何もしない（位置なしでも投稿はできる）
    if (!window.google?.maps?.importLibrary) return

    const { PlaceAutocompleteElement } = await google.maps.importLibrary("places")
    // 日本のお店だけを候補に出す
    this.autocomplete = new PlaceAutocompleteElement({ includedRegionCodes: ["jp"] })
    this.containerTarget.appendChild(this.autocomplete)
    this.autocomplete.addEventListener("gmp-select", this.select)
  }

  // 画面から外れるときに動く（ページを戻ったときに検索欄が2つ並ぶのを防ぐ）
  disconnect() {
    this.autocomplete?.remove()
  }

  // 候補が選ばれたときに動く
  select = async ({ placePrediction }) => {
    const place = placePrediction.toPlace()
    // 必要な情報だけをGoogleから取ってくる
    await place.fetchFields({ fields: ["id", "displayName", "formattedAddress", "location"] })

    this.addressTarget.value   = place.formattedAddress
    this.latitudeTarget.value  = place.location.lat()
    this.longitudeTarget.value = place.location.lng()
    this.placeIdTarget.value   = place.id
    this.selectedTarget.textContent = `選択中：${place.displayName}（${place.formattedAddress}）`
  }

  // 「場所をクリア」ボタンで動く
  clear() {
    [this.addressTarget, this.latitudeTarget, this.longitudeTarget, this.placeIdTarget]
      .forEach((el) => (el.value = ""))
    this.selectedTarget.textContent = ""
  }
}