;;; autosemicol.el --- automatic semicolon insertion -*- lexical-binding: t -*-

;;(require 'cl)

;; this package provides a minor mode for C++ to automatically insert semicolons where necessary
;; after electric-pair mode did its thing. for instance, when defining structs.

(defun impl--treesit-find-struct-at (p)
  (treesit-parent-until
   (treesit-node-at p)
   (lambda (n)
     (equal
      (treesit-node-type n)
      "field_declaration_list"))))

(defun impl--advice-delete (n &optional kf)
  (let ((start (max (point-min) (- (point) (abs n)))))
    (setq semicol-node-list (cl-remove-if-not (lambda (x) (impl--treesit-find-struct-at x)) semicol-node-list))))

(defun autosemicol-main ()
  (when (eq major-mode 'c++-ts-mode)
      (let ((tn (impl--treesit-find-struct-at (point))))
	(when tn
	  (unless (member (treesit-node-start tn) semicol-node-list)
	    (goto-char (treesit-node-end tn))
	    (insert ";")
	    (add-to-list 'semicol-node-list (treesit-node-start tn)))))))

;;(when (equal (treesit-node-type (treesit-node-parent (treesit-node-at (point)))) "field_declaration_list") (goto-char (treesit-node-end (treesit-node-parent (treesit-node-at (point))))) (insert ";"))


(define-minor-mode autosemicol-mode
  "semicolons"
  :global nil
  (setq semicol-node-list '())
  
  (if autosemicol-mode
      (progn
       (add-hook 'post-self-insert-hook #'autosemicol-main 99)
       (advice-add #'delete-char :after #'impl--advice-delete)
       (advice-add #'delete-region :after #'impl--advice-delete))
      (remove-hook 'post-self-insert-hook #'autosemicol-main)))

(provide 'autosemicol)
