resource "aws_instance" "my_vm" {
  ami           = "ami-0464f90f5928bccb8"
  instance_type = "t2.micro"

  tags = {
    Name = "MyFirstEC2Instance"
  }
}