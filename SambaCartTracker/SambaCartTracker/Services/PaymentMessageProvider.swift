//
//  PaymentMessageProvider.swift
//  SambaCartTracker
//

import Foundation

/// Stateless service providing customer-facing messages in Portuguese
/// for every combination of payment method and status.
struct PaymentMessageProvider {

    // MARK: - Status Title

    static func statusTitle(for payment: Payment) -> String {
        switch (payment.paymentMethod, payment.status) {
        // PIX
        case (.pix, .initiated):
            return "Pagamento PIX iniciado"
        case (.pix, .pending) where payment.isStale:
            return "PIX não confirmado"
        case (.pix, .pending):
            return "Aguardando confirmação do PIX"
        case (.pix, .completed):
            return "Pagamento PIX confirmado!"
        case (.pix, .failed):
            return "PIX não concluído"
        case (.pix, .expired):
            return "Código PIX expirado"
        case (.pix, .refunded):
            return "Reembolso PIX processado"

        // Boleto
        case (.boleto, .initiated):
            return "Boleto sendo gerado"
        case (.boleto, .pending) where payment.isStale:
            return "Boleto próximo do vencimento"
        case (.boleto, .pending):
            return "Aguardando pagamento do boleto"
        case (.boleto, .completed):
            return "Boleto compensado!"
        case (.boleto, .expired):
            return "Boleto vencido"
        case (.boleto, .failed):
            return "Falha no boleto"
        case (.boleto, .refunded):
            return "Reembolso do boleto processado"

        // Card
        case (.creditCard, .initiated):
            return "Processando cartão de crédito"
        case (.creditCard, .authorized) where payment.isStale:
            return "Autorização pendente há \(payment.daysSinceUpdate) dias"
        case (.creditCard, .authorized):
            return "Cartão autorizado"
        case (.creditCard, .captured):
            return "Pagamento capturado no cartão!"
        case (.creditCard, .completed):
            return "Pagamento no cartão concluído!"
        case (.creditCard, .failed):
            return "Cartão recusado"
        case (.creditCard, .refunded):
            return "Estorno no cartão processado"

        default:
            return payment.status.displayName
        }
    }

    // MARK: - Status Description

    static func statusDescription(for payment: Payment) -> String {
        switch (payment.paymentMethod, payment.status) {
        // PIX
        case (.pix, .initiated):
            return "Seu código PIX foi gerado. Escaneie o QR Code ou copie o código para realizar o pagamento no seu app bancário."
        case (.pix, .pending) where payment.isStale:
            return "Seu pagamento PIX ainda não foi confirmado após \(payment.minutesSinceUpdate) minutos. O PIX é instantâneo — se já realizou o pagamento, entre em contato com o suporte."
        case (.pix, .pending):
            return "Aguardando confirmação do PIX. Se você já aprovou no app do banco, a confirmação chega em segundos."
        case (.pix, .completed):
            return "Pagamento PIX confirmado! Seu pedido já está sendo preparado."
        case (.pix, .failed):
            return "O pagamento PIX não foi concluído. Tente novamente ou escolha outro método de pagamento."
        case (.pix, .expired):
            return "O código PIX expirou. Gere um novo código para completar sua compra."
        case (.pix, .refunded):
            return "Reembolso do PIX processado. O valor de \(payment.formattedAmount) será devolvido à sua conta em instantes."

        // Boleto
        case (.boleto, .initiated):
            return "Seu boleto está sendo gerado. Você poderá pagá-lo em qualquer banco, lotérica ou pelo internet banking."
        case (.boleto, .pending) where payment.isStale:
            let days = payment.daysSinceUpdate
            return "Seu boleto está pendente há \(days) dias e pode estar próximo do vencimento. Realize o pagamento o quanto antes para evitar a expiração."
        case (.boleto, .pending):
            return "Boleto gerado com sucesso. Realize o pagamento antes do vencimento. A confirmação leva de 1 a 3 dias úteis após o pagamento — isso é normal para boletos."
        case (.boleto, .completed):
            return "O pagamento do boleto foi confirmado! Seu pedido está sendo processado."
        case (.boleto, .expired):
            return "O prazo do seu boleto expirou. Gere um novo boleto ou escolha outro método de pagamento para completar sua compra."
        case (.boleto, .failed):
            return "Houve um problema com seu boleto. Gere um novo ou tente outro método de pagamento."
        case (.boleto, .refunded):
            return "Reembolso do boleto processado. O valor de \(payment.formattedAmount) será devolvido à sua conta em até 10 dias úteis."

        // Card
        case (.creditCard, .initiated):
            return "Estamos processando o pagamento no seu cartão de crédito. Aguarde alguns instantes."
        case (.creditCard, .authorized) where payment.isStale:
            let days = payment.daysSinceUpdate
            return "Seu pagamento foi autorizado há \(days) dias mas ainda não foi capturado. Se seu pedido não foi atualizado, entre em contato conosco."
        case (.creditCard, .authorized):
            return "Seu banco aprovou o pagamento. O valor será cobrado quando o pedido for enviado. Você pode ver uma reserva temporária na fatura do cartão — isso é normal."
        case (.creditCard, .captured):
            return "Pagamento capturado com sucesso! O valor será lançado na sua próxima fatura do cartão."
        case (.creditCard, .completed):
            return "Pagamento no cartão concluído! Seu pedido está confirmado."
        case (.creditCard, .failed):
            return "Pagamento recusado pelo banco. Verifique os dados do cartão, tente outro cartão ou entre em contato com seu banco."
        case (.creditCard, .refunded):
            return "Reembolso processado. O valor de \(payment.formattedAmount) será estornado no seu cartão em até 10 dias úteis."

        default:
            return "Status do pagamento: \(payment.status.displayName)."
        }
    }

    // MARK: - Next Step Message

    static func nextStepMessage(for payment: Payment) -> String? {
        switch (payment.paymentMethod, payment.status) {
        // PIX
        case (.pix, .initiated):
            return "Escaneie o QR Code ou copie o código PIX para pagar no seu app bancário."
        case (.pix, .pending) where payment.isStale:
            return "Verifique seu app bancário. Se o pagamento foi realizado, entre em contato com o suporte."
        case (.pix, .pending):
            return "Abra seu aplicativo bancário e confirme o pagamento PIX. A confirmação é instantânea."
        case (.pix, .completed):
            return nil
        case (.pix, .failed):
            return "Gere um novo código PIX ou escolha outro método de pagamento."
        case (.pix, .expired):
            return "Gere um novo código PIX para completar a compra."
        case (.pix, .refunded):
            return nil

        // Boleto
        case (.boleto, .initiated):
            return "Aguarde a geração do boleto. Estará disponível em instantes."
        case (.boleto, .pending) where payment.isStale:
            return "Pague o boleto imediatamente para evitar que expire."
        case (.boleto, .pending):
            return "Pague o boleto em qualquer banco, lotérica ou pelo internet banking."
        case (.boleto, .completed):
            return nil
        case (.boleto, .expired):
            return "Gere um novo boleto ou escolha outro método de pagamento."
        case (.boleto, .failed):
            return "Gere um novo boleto ou tente outro método de pagamento."
        case (.boleto, .refunded):
            return nil

        // Card
        case (.creditCard, .initiated):
            return "Aguarde enquanto processamos seu pagamento no cartão."
        case (.creditCard, .authorized) where payment.isStale:
            return "Se seu pedido não foi atualizado, entre em contato com o suporte."
        case (.creditCard, .authorized):
            return "Nenhuma ação necessária. O valor será cobrado automaticamente no envio."
        case (.creditCard, .captured):
            return nil
        case (.creditCard, .completed):
            return nil
        case (.creditCard, .failed):
            return "Verifique os dados do cartão e tente novamente, ou use outro método de pagamento."
        case (.creditCard, .refunded):
            return nil

        default:
            return nil
        }
    }

    // MARK: - Expected Timeline

    static func expectedTimeline(for payment: Payment) -> String {
        switch (payment.paymentMethod, payment.status) {
        // PIX
        case (.pix, .initiated), (.pix, .pending):
            return "Confirmação em segundos"
        case (.pix, .completed):
            return "Pedido em preparação"
        case (.pix, .failed), (.pix, .expired):
            return "Novo código PIX disponível imediatamente"
        case (.pix, .refunded):
            return "Reembolso instantâneo na sua conta"

        // Boleto
        case (.boleto, .initiated):
            return "Boleto disponível em instantes"
        case (.boleto, .pending):
            return "1 a 3 dias úteis após o pagamento"
        case (.boleto, .completed):
            return "Pedido em preparação"
        case (.boleto, .failed):
            return "Novo boleto disponível imediatamente"
        case (.boleto, .expired):
            return "Gere um novo boleto para prosseguir"
        case (.boleto, .refunded):
            return "Reembolso em até 10 dias úteis"

        // Card
        case (.creditCard, .initiated):
            return "Resposta do banco em segundos"
        case (.creditCard, .authorized):
            return "Captura automática no envio do pedido"
        case (.creditCard, .captured), (.creditCard, .completed):
            return "Pedido confirmado e em preparação"
        case (.creditCard, .failed):
            return "Tente novamente a qualquer momento"
        case (.creditCard, .refunded):
            return "Estorno no cartão em até 10 dias úteis"

        default:
            return ""
        }
    }

    // MARK: - Action Button Title

    /// Returns the label for the primary action button, or nil if no action is available.
    static func actionTitle(for payment: Payment) -> String? {
        switch (payment.paymentMethod, payment.status) {
        case (.pix, .initiated), (.pix, .pending):
            return "Copiar código PIX"
        case (.boleto, .pending):
            return "Copiar código de barras"
        case (.boleto, .expired):
            return "Gerar novo boleto"
        case (.creditCard, .failed):
            return "Tentar novamente"
        default:
            return nil
        }
    }

    /// SF Symbol name for the action button icon.
    static func actionIcon(for payment: Payment) -> String? {
        switch (payment.paymentMethod, payment.status) {
        case (.pix, .initiated), (.pix, .pending):
            return "doc.on.doc"
        case (.boleto, .pending):
            return "barcode"
        case (.boleto, .expired), (.creditCard, .failed):
            return "arrow.clockwise"
        default:
            return nil
        }
    }

    // MARK: - Alert Message

    static func alertMessage(for payment: Payment) -> String? {
        guard payment.isStale else { return nil }

        switch (payment.paymentMethod, payment.status) {
        case (.pix, .pending):
            return "PIX pendente há \(payment.minutesSinceUpdate) minutos. O PIX é instantâneo — se já realizou o pagamento, entre em contato com o suporte."
        case (.boleto, .pending):
            return "Boleto pendente há \(payment.daysSinceUpdate) dias. Realize o pagamento o quanto antes para evitar que o boleto expire."
        case (.creditCard, .authorized):
            return "Cartão autorizado há \(payment.daysSinceUpdate) dias sem captura. Se seu pedido não foi atualizado, entre em contato conosco."
        default:
            return nil
        }
    }
}
