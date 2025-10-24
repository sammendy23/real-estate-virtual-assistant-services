;; Real Estate Virtual Assistant Platform

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-completed (err u103))

(define-map clients
    { client-id: uint }
    {
        agent: principal,
        company-name: (string-ascii 100),
        active: bool,
        registration-date: uint
    }
)

(define-map tasks
    { task-id: uint }
    {
        client-id: uint,
        task-type: (string-ascii 50),
        description: (string-ascii 300),
        assigned-to: (optional principal),
        status: (string-ascii 20),
        priority: (string-ascii 10),
        due-date: uint,
        completed-date: (optional uint)
    }
)

(define-map communications
    { communication-id: uint }
    {
        client-id: uint,
        recipient: principal,
        message-type: (string-ascii 30),
        sent-date: uint,
        status: (string-ascii 20)
    }
)

(define-data-var client-nonce uint u0)
(define-data-var task-nonce uint u0)
(define-data-var communication-nonce uint u0)

(define-read-only (get-client (client-id uint))
    (map-get? clients { client-id: client-id })
)

(define-read-only (get-task (task-id uint))
    (map-get? tasks { task-id: task-id })
)

(define-read-only (get-communication (communication-id uint))
    (map-get? communications { communication-id: communication-id })
)

(define-public (register-client (agent principal) (company-name (string-ascii 100)))
    (let
        (
            (new-client-id (+ (var-get client-nonce) u1))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (map-set clients
            { client-id: new-client-id }
            {
                agent: agent,
                company-name: company-name,
                active: true,
                registration-date: stacks-block-height
            }
        )
        (var-set client-nonce new-client-id)
        (ok new-client-id)
    )
)

(define-public (create-task (client-id uint) (task-type (string-ascii 50)) (description (string-ascii 300)) (priority (string-ascii 10)) (due-date uint))
    (let
        (
            (client (unwrap! (map-get? clients { client-id: client-id }) err-not-found))
            (new-task-id (+ (var-get task-nonce) u1))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (map-set tasks
            { task-id: new-task-id }
            {
                client-id: client-id,
                task-type: task-type,
                description: description,
                assigned-to: none,
                status: "pending",
                priority: priority,
                due-date: due-date,
                completed-date: none
            }
        )
        (var-set task-nonce new-task-id)
        (ok new-task-id)
    )
)

(define-public (assign-task (task-id uint) (assistant principal))
    (let
        (
            (task (unwrap! (map-get? tasks { task-id: task-id }) err-not-found))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (map-set tasks
            { task-id: task-id }
            (merge task { assigned-to: (some assistant), status: "assigned" })
        )
        (ok true)
    )
)

(define-public (complete-task (task-id uint))
    (let
        (
            (task (unwrap! (map-get? tasks { task-id: task-id }) err-not-found))
        )
        (asserts! (is-some (get assigned-to task)) err-unauthorized)
        (asserts! (is-eq (unwrap-panic (get assigned-to task)) tx-sender) err-unauthorized)
        (asserts! (not (is-eq (get status task) "completed")) err-already-completed)
        (map-set tasks
            { task-id: task-id }
            (merge task { status: "completed", completed-date: (some stacks-block-height) })
        )
        (ok true)
    )
)

(define-public (log-communication (client-id uint) (recipient principal) (message-type (string-ascii 30)))
    (let
        (
            (client (unwrap! (map-get? clients { client-id: client-id }) err-not-found))
            (new-communication-id (+ (var-get communication-nonce) u1))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (map-set communications
            { communication-id: new-communication-id }
            {
                client-id: client-id,
                recipient: recipient,
                message-type: message-type,
                sent-date: stacks-block-height,
                status: "sent"
            }
        )
        (var-set communication-nonce new-communication-id)
        (ok new-communication-id)
    )
)

(define-public (update-client-status (client-id uint) (active bool))
    (let
        (
            (client (unwrap! (map-get? clients { client-id: client-id }) err-not-found))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (map-set clients
            { client-id: client-id }
            (merge client { active: active })
        )
        (ok true)
    )
)


;; title: assistant-platform
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

