require "application_system_test_case"

class InstalacaoTest < ApplicationSystemTestCase
  test "o botão de instalação só aparece quando o navegador permite" do
    visit root_path

    # O Chrome do teste às vezes manda um aviso de verdade; começamos do zero
    page.execute_script(<<~JS)
    window.pedidoDeInstalacao = null
    document.dispatchEvent(new CustomEvent("instalacao:mudou"))
    JS
    assert_no_selector "button[aria-label='Instalar o app']"

    # Imita o aviso que o Chrome manda quando o app pode ser instalado
    page.execute_script(<<~JS)
    const aviso = new Event("beforeinstallprompt")
    aviso.prompt = () => {}
    aviso.userChoice = Promise.resolve({ outcome: "dismissed" })
    window.dispatchEvent(aviso)
    JS
    assert_selector "button[aria-label='Instalar o app']"

    find("button[aria-label='Instalar o app']").click
    assert_no_selector "button[aria-label='Instalar o app']"
  end
end
