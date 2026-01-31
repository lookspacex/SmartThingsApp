
import UIKit

class ViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = .red
        let button = UIButton(type: .system)
        button.addTarget(self, action: #selector(gotoTestVc), for: .touchUpInside)
        button.frame = CGRect(x: 100, y: 100, width: 100, height: 100)
        button.setTitle("登陆", for: .normal)
        self.view.addSubview(button)
        
        let bt = UIButton(type: .system)
        bt.addTarget(self, action: #selector(authClick), for: .touchUpInside)
        bt.frame = CGRect(x: 100, y: 300, width: 100, height: 100)
        bt.setTitle("搜前", for: .normal)
        self.view.addSubview(bt)
    }
    
    @objc func click(){
        print("click")
        /**
          已经请求成功了
         */
        APIServer.signup(email: "weijiafei8229@gmail.com") { result in
            switch result {
            case .success(let data):
                print(data.apiKey)
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
        

    }
    
    @objc func authClick(){
        let apiKey = KeychainStore.shared.apiKey ?? ""
        // 
        // 这个暂时是默认的呢用来测试的呢 1fa5eec7-c201-4f00-b963-559e4ada3eed MjvAL0irYVUSJv96tkGkoRjEK-6KPcrw6MuXwG2oho8 weijiafei822@gmail.com
        let vc = WebAuthViewController(apiKey: "MjvAL0irYVUSJv96tkGkoRjEK-6KPcrw6MuXwG2oho8", onResult: { result in
            print(result)
        })
        present(UINavigationController(rootViewController: vc), animated: true)
    }
    
    @objc func gotoTestVc(){
        let vc = SkydivingStyleViewController()
        present(UINavigationController(rootViewController: vc), animated: true)
    }
    
}



