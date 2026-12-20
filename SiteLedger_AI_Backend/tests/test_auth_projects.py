import tempfile
import unittest
from pathlib import Path
from app import create_app

class AuthProjectTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        root=Path(self.tmp.name)
        self.app=create_app({'TESTING':True,'DATA_DIR':str(root),'SQLITE_PATH':str(root/'test.sqlite3'),'UPLOAD_DIR':str(root/'files'),'TOKEN_SECRET':'test-secret-'+'x'*48,'AUTH_MODE':'local','DATABASE_URL':'','STORAGE_MODE':'local','ALLOW_DEMO_LOGIN':False,'ALLOW_LOCAL_SIGNUP':True,'SYNC_AUDITS':True,'ML_ENABLED':False})
        self.client=self.app.test_client()
    def tearDown(self):
        self.app.extensions['siteledger_pool'].shutdown(wait=True)
        self.tmp.cleanup()
    def test_register_login_and_owner_scoped_projects(self):
        response=self.client.post('/api/auth/register',json={'email':'one@example.test','password':'a-strong-test-password','full_name':'Test User'})
        self.assertEqual(response.status_code,201,response.json)
        token=response.json['access_token']
        headers={'Authorization':'Bearer '+token}
        created=self.client.post('/api/projects',headers=headers,json={'name':'Test site','location_label':'Peshawar'})
        self.assertEqual(created.status_code,201,created.json)
        self.assertEqual(self.client.get('/api/projects',headers=headers).json['projects'][0]['name'],'Test site')
        self.assertEqual(self.client.get('/api/projects').status_code,401)
        login=self.client.post('/api/auth/login',json={'email':'one@example.test','password':'a-strong-test-password'})
        self.assertEqual(login.status_code,200,login.json)
        self.assertEqual(self.client.post('/api/auth/demo-login').status_code,404)

if __name__=='__main__':unittest.main()
